#!/usr/bin/env python3
"""Bound Neovim LSP logs with copytruncate, preserving open append handles.

Archives contain up to 10 MiB each; keep three. Like logrotate copytruncate,
an entry written between the last size check and truncate can be lost.
The initial complete legacy log is backed up separately during installation.
"""
import argparse
import fcntl
import json
import os
from pathlib import Path
import stat
import tempfile


def rotate(path, max_bytes=10 * 1024 * 1024, keep=3):
    path = Path(path)
    if not path.exists():
        return {"action": "missing"}
    nofollow = getattr(os, "O_NOFOLLOW", 0)
    lockfd = os.open(str(path) + ".rotate.lock", os.O_CREAT | os.O_RDWR | nofollow, 0o600)
    try:
        try:
            fcntl.flock(lockfd, fcntl.LOCK_EX | fcntl.LOCK_NB)
        except BlockingIOError:
            return {"action": "busy"}
        fd = os.open(path, os.O_RDWR | nofollow)
        try:
            info = os.fstat(fd)
            if not stat.S_ISREG(info.st_mode) or info.st_uid != os.getuid():
                raise ValueError("LSP log must be a regular file owned by the current user")
            if info.st_size < max_bytes:
                return {"action": "unchanged", "bytes": info.st_size}
            # Retry an actively growing file rather than discarding a large suffix.
            for _ in range(3):
                size = os.fstat(fd).st_size
                content = os.pread(fd, max_bytes, max(0, size - max_bytes))
                if os.fstat(fd).st_size == size:
                    break
            else:
                return {"action": "growing"}
            tmpfd, tmpname = tempfile.mkstemp(prefix=path.name + ".rotate-", dir=path.parent)
            try:
                with os.fdopen(tmpfd, "wb") as target:
                    target.write(content)
                    target.flush()
                    os.fsync(target.fileno())
                if os.fstat(fd).st_size != size:
                    return {"action": "growing"}
                for n in range(keep - 1, 0, -1):
                    source = Path(str(path) + f".{n}")
                    if source.exists():
                        os.replace(source, str(path) + f".{n + 1}")
                os.replace(tmpname, str(path) + ".1")
                # Keep the inode: existing Neovim append handles remain valid.
                os.ftruncate(fd, 0)
                os.fsync(fd)
                return {"action": "rotated", "previous_bytes": size, "archive_bytes": len(content)}
            finally:
                if os.path.exists(tmpname):
                    os.unlink(tmpname)
        finally:
            os.close(fd)
    finally:
        os.close(lockfd)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("path")
    args = parser.parse_args()
    print(json.dumps(rotate(args.path)))
