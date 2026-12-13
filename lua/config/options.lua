-- Options are automatically loaded before lazy.nvim startup
-- Default options that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua
-- Add any additional options here
-- Enable clipboard sharing with OSC 52 when in an SSH session
vim.g.clipboard = {
  name = "OSC 52",
  copy = {
    ["+"] = require("vim.ui.clipboard.osc52").copy("+"),
    ["*"] = require("vim.ui.clipboard.osc52").copy("*"),
  },
  paste = {
    ["+"] = require("vim.ui.clipboard.osc52").paste("+"),
    ["*"] = require("vim.ui.clipboard.osc52").paste("*"),
  },
}

-- Select ty as the Python type checker; Ruff handles linting and formatting.
vim.g.lazyvim_python_lsp = "ty"

-- Use the verified user-level Node even when the editor inherits an older PATH.
local node_bin = vim.fn.expand("~/.local/opt/node-current/bin")
if vim.fn.executable(node_bin .. "/node") == 1 then
  vim.env.PATH = node_bin .. ":" .. (vim.env.PATH or "")
end

require("config.lsp-log-rotation").setup()

-- Prefer project-declared formatting; leave other formatters/LSP fallback intact.
vim.g.lazyvim_prettier_needs_config = true
-- Keep LSP detection and existing Lua roots, with explicit project markers
-- before a language server has attached.
vim.g.root_spec = { "lsp", { ".git", "lua", "pyproject.toml", "Cargo.toml", "package.json" }, "cwd" }

-- Keep vertical context comfortable and native popups crisp against wallpaper.
vim.opt.scrolloff = 8
vim.opt.pumblend = 0
