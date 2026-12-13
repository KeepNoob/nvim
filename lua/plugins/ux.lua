-- Interactive UX upgrades: native virtual_lines diagnostics, incline split badges,
-- local-only smear cursor, markdown rendering polish, and gitsigns blame toggle.
if vim.g.vscode then
  return {}
end

return {
  {
    "neovim/nvim-lspconfig",
    opts = function(_, opts)
      opts.diagnostics = vim.tbl_deep_extend("force", opts.diagnostics or {}, {
        virtual_text = false,
        virtual_lines = { current_line = true },
      })
      Snacks.toggle({
        name = "Diagnostic Virtual Lines",
        get = function()
          local cfg = vim.diagnostic.config()
          return cfg and cfg.virtual_lines ~= false and cfg.virtual_lines ~= nil
        end,
        set = function(state)
          if state then
            vim.diagnostic.config({
              virtual_text = false,
              virtual_lines = { current_line = true },
            })
          else
            vim.diagnostic.config({
              virtual_lines = false,
              virtual_text = { spacing = 4, source = "if_many", prefix = "●" },
            })
          end
        end,
      }):map("<leader>uv")
    end,
  },
  {
    "b0o/incline.nvim",
    event = "VeryLazy",
    opts = function()
      local c = require("catppuccin.palettes").get_palette("macchiato")
      local icons = LazyVim.config.icons.diagnostics
      return {
        highlight = {
          groups = {
            InclineNormal = { guibg = "NONE" },
            InclineNormalNC = { guibg = "NONE" },
          },
        },
        window = {
          padding = 0,
          margin = { horizontal = 1, vertical = 1 },
          placement = { horizontal = "right", vertical = "top" },
          winhighlight = {
            active = { Normal = "Normal" },
            inactive = { Normal = "Normal" },
          },
        },
        hide = {
          cursorline = "focused_win",
        },
        render = function(props)
          if vim.bo[props.buf].buftype ~= "" then
            return {}
          end
          local bufname = vim.api.nvim_buf_get_name(props.buf)
          if bufname == "" then
            return {}
          end
          local filename = vim.fn.fnamemodify(bufname, ":t")
          local modified = vim.bo[props.buf].modified
          local ok, mini_icons = pcall(require, "mini.icons")
          local ft_icon, ft_fg = "", c.lavender
          if ok then
            local icon, hl = mini_icons.get("file", filename)
            ft_icon = icon or ""
            if hl then
              local h = vim.api.nvim_get_hl(0, { name = hl, link = false })
              if h and h.fg then
                ft_fg = string.format("#%06x", h.fg)
              end
            end
          end

          local diag = {}
          for _, spec in ipairs({
            { sev = vim.diagnostic.severity.ERROR, icon = icons.Error, fg = c.red },
            { sev = vim.diagnostic.severity.WARN, icon = icons.Warn, fg = c.yellow },
          }) do
            local n = #vim.diagnostic.get(props.buf, { severity = spec.sev })
            if n > 0 then
              diag[#diag + 1] = { " " .. spec.icon .. n, guifg = props.focused and spec.fg or c.overlay1 }
            end
          end

          local bg = props.focused and c.mantle or c.crust
          local name_fg = props.focused and c.text or c.overlay1
          local accent_fg = props.focused and c.lavender or c.surface2
          local res = {
            { "", guifg = bg, guibg = "NONE" },
            { " ", guibg = bg },
          }
          if ft_icon ~= "" then
            res[#res + 1] = { ft_icon .. " ", guifg = props.focused and ft_fg or c.overlay1, guibg = bg }
          end
          res[#res + 1] = { filename, guifg = name_fg, guibg = bg, gui = props.focused and "bold" or "none" }
          if modified then
            res[#res + 1] = { " ●", guifg = props.focused and c.peach or c.overlay1, guibg = bg }
          end
          for _, item in ipairs(diag) do
            item.guibg = bg
            res[#res + 1] = item
          end
          res[#res + 1] = { " ", guifg = accent_fg, guibg = bg }
          res[#res + 1] = { "", guifg = bg, guibg = "NONE" }
          return res
        end,
      }
    end,
  },
  {
    "sphamba/smear-cursor.nvim",
    event = "VeryLazy",
    cond = function()
      return not vim.g.vscode and not vim.env.SSH_CONNECTION
    end,
    opts = {
      smear_insert_mode = false,
      stiffness = 0.8,
      trailing_stiffness = 0.55,
      distance_stop_animating = 0.5,
      cursor_color = "#b7bdf8",
    },
  },
  {
    "MeanderingProgrammer/render-markdown.nvim",
    optional = true,
    opts = {
      heading = {
        sign = false,
        icons = { "󰲡 ", "󰲣 ", "󰲥 ", "󰲧 ", "󰲩 ", "󰲫 " },
      },
      checkbox = {
        enabled = true,
        unchecked = { icon = "󰄱 " },
        checked = { icon = "󰱒 " },
      },
      code = {
        sign = false,
        width = "block",
        border = "thin",
        right_pad = 2,
      },
    },
  },
  {
    "lewis6991/gitsigns.nvim",
    opts = function(_, opts)
      opts.current_line_blame = false
      opts.current_line_blame_opts = {
        virt_text = true,
        virt_text_pos = "eol",
        delay = 400,
      }
      opts.current_line_blame_formatter = "  <author>, <author_time:%R> · <summary>"
      Snacks.toggle({
        name = "Git Inline Blame",
        get = function()
          return require("gitsigns.config").config.current_line_blame
        end,
        set = function(state)
          require("gitsigns").toggle_current_line_blame(state)
        end,
      }):map("<leader>uB")
    end,
  },
}
