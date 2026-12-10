return {
  {
    "stevearc/conform.nvim",
    optional = true,
    opts = function(_, opts)
      local wrapper = vim.fn.stdpath("config") .. "/scripts/prettier-fast.py"
      local package = vim.fn.stdpath("data") .. "/mason/packages/prettier/node_modules/prettier"
      local cache = vim.fn.stdpath("cache") .. "/prettier-fast"
      local node = vim.fn.expand("~/.local/opt/node-current/bin/node")
      local resolve = require("conform.util").from_node_modules("prettier")
      local function command(self, ctx)
        local found = resolve(self, ctx)
        return found == "prettier" and wrapper or found
      end
      local function prefix()
        return { "--source", package, "--cache-root", cache, "--node", node }
      end
      opts.formatters.prettier = vim.tbl_deep_extend("force", opts.formatters.prettier or {}, {
        command = command,
        prepend_args = function(self, ctx)
          return command(self, ctx) == wrapper and prefix() or {}
        end,
        condition = function(self, ctx)
          if vim.g.lazyvim_prettier_needs_config ~= true then return true end
          local cmd = { command(self, ctx) }
          if cmd[1] == wrapper then vim.list_extend(cmd, prefix()) end
          vim.list_extend(cmd, { "--find-config-path", ctx.filename })
          return vim.system(cmd, { cwd = ctx.dirname, text = true }):wait(5000).code == 0
        end,
      })
    end,
  },
}
