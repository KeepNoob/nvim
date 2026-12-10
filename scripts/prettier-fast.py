#!/usr/bin/python3
"""Private, auto-refreshed Mason Prettier copy for large Linux hosts.

Prettier bundles fast-glob's eager os.cpus().length. On this host reading all
CPU details takes seconds. Use Node's availableParallelism() for this count.
The installed package remains pristine; project-local Prettier is not routed here.
"""
import argparse,fcntl,hashlib,json,os
from pathlib import Path
import shutil,tempfile

def prepare(source,cache):
 source=Path(source).resolve();cache=Path(cache)
 files=sorted(x for x in source.rglob('*') if x.is_file())
 stamp=[(str(x.relative_to(source)),x.stat().st_size,x.stat().st_mtime_ns) for x in files]
 key=hashlib.sha256(json.dumps([3,str(source),stamp]).encode()).hexdigest()
 cache.mkdir(parents=True,exist_ok=True,mode=0o700)
 dest=cache/key
 with (cache/'build.lock').open('a') as lock:
  fcntl.flock(lock,fcntl.LOCK_EX)
  if not (dest/'ready.json').exists():
   with tempfile.TemporaryDirectory(prefix='.build-',dir=cache) as td:
    td=Path(td);pkg=td/'prettier';shutil.copytree(source,pkg)
    index=pkg/'index.mjs';text=index.read_text()
    old='Math.max(os.cpus().length, 1)'
    new='Math.max(typeof os.availableParallelism === "function" ? os.availableParallelism() : os.cpus().length, 1)'
    count=text.count(old)
    if count==1:index.write_text(text.replace(old,new,1))
    (td/'ready.json').write_text(json.dumps({'source':str(source),'patch_count':1 if count==1 else 0,'signature':key}))
    os.replace(td,dest)
 return dest/'prettier/bin/prettier.cjs'

if __name__=='__main__':
 parser=argparse.ArgumentParser(add_help=False)
 parser.add_argument('--source',required=True);parser.add_argument('--cache-root',required=True);parser.add_argument('--node',required=True);parser.add_argument('--prepare',action='store_true')
 args,rest=parser.parse_known_args()
 target=prepare(args.source,args.cache_root)
 if args.prepare:print(target)
 else:os.execv(args.node,[args.node,str(target),*rest])
