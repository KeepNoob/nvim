-- Frosted floating cards over a transparent Catppuccin Macchiato canvas.
if vim.g.vscode then
  return {}
end

local border = "rounded"

return {
  {
    "catppuccin/nvim",
    name = "catppuccin",
    init = function()
      vim.o.winborder = border
    end,
    opts = {
      flavour = "macchiato", -- latte, frappe, macchiato, mocha
      transparent_background = true,
      float = {
        transparent = false,
        solid = false,
      },
      lsp_styles = {
        inlay_hints = {
          background = false,
        },
      },
      custom_highlights = function(c)
        return {
          -- Transparent editor canvas
          Normal = { bg = "NONE" },
          NormalNC = { bg = "NONE" },
          SignColumn = { bg = "NONE" },
          EndOfBuffer = { bg = "NONE", fg = c.surface1 },
          WinSeparator = { bg = "NONE", fg = c.surface2 },
          StatusLine = { bg = "NONE" },
          StatusLineNC = { bg = "NONE" },
          TabLineFill = { bg = "NONE" },

          -- Boosted code readability over terminal wallpaper
          Comment = { fg = c.overlay2, italic = true },
          LineNr = { fg = c.overlay1 },
          CursorLineNr = { fg = c.peach, bold = true },
          CursorLine = { bg = c.surface0 },
          Visual = { bg = c.surface1, bold = true },
          LspInlayHint = { fg = c.overlay1, bg = "NONE", italic = true },
          TreesitterContext = { bg = c.mantle },
          TreesitterContextLineNumber = { bg = c.mantle, fg = c.overlay1 },
          TreesitterContextBottom = { sp = c.surface1, underline = true },
          DiagnosticVirtualLinesError = { fg = c.red, bg = "NONE", italic = true },
          DiagnosticVirtualLinesWarn = { fg = c.yellow, bg = "NONE", italic = true },
          DiagnosticVirtualLinesInfo = { fg = c.sky, bg = "NONE", italic = true },
          DiagnosticVirtualLinesHint = { fg = c.teal, bg = "NONE", italic = true },
          SnacksIndent = { fg = c.surface1 },
          SnacksIndentScope = { fg = c.lavender },

          -- Solid dark floating cards (Mantle surface + refined borders)
          NormalFloat = { bg = c.mantle, fg = c.text },
          FloatBorder = { bg = c.mantle, fg = c.lavender },
          FloatTitle = { bg = c.lavender, fg = c.crust, bold = true },
          FloatFooter = { bg = c.mantle, fg = c.subtext0 },
          Pmenu = { bg = c.mantle, fg = c.text },
          PmenuSel = { bg = c.surface0, fg = c.text, bold = true },
          PmenuSbar = { bg = c.mantle },
          PmenuThumb = { bg = c.surface2 },

          -- Blink completion card
          BlinkCmpMenu = { bg = c.mantle, fg = c.text },
          BlinkCmpMenuBorder = { bg = c.mantle, fg = c.lavender },
          BlinkCmpMenuSelection = { bg = c.surface0, bold = true },
          BlinkCmpDoc = { bg = c.mantle, fg = c.text },
          BlinkCmpDocBorder = { bg = c.mantle, fg = c.surface2 },
          BlinkCmpSignatureHelp = { bg = c.mantle, fg = c.text },
          BlinkCmpSignatureHelpBorder = { bg = c.mantle, fg = c.surface2 },

          -- Snacks Picker, Explorer & Notifier cards
          SnacksBackdrop = { bg = c.crust },
          SnacksPicker = { bg = c.mantle, fg = c.text },
          SnacksPickerNormal = { bg = c.mantle, fg = c.text },
          SnacksPickerInput = { bg = c.mantle, fg = c.text },
          SnacksPickerList = { bg = c.mantle, fg = c.text },
          SnacksPickerPreview = { bg = c.base, fg = c.text },
          SnacksPickerBorder = { bg = c.mantle, fg = c.surface2 },
          SnacksPickerInputBorder = { bg = c.mantle, fg = c.lavender },
          SnacksPickerPreviewBorder = { bg = c.base, fg = c.surface2 },
          SnacksPickerTitle = { bg = c.lavender, fg = c.crust, bold = true },
          SnacksPickerInputTitle = { bg = c.mauve, fg = c.crust, bold = true },
          SnacksPickerPreviewTitle = { bg = c.sky, fg = c.crust, bold = true },
          SnacksPickerListTitle = { bg = c.blue, fg = c.crust, bold = true },
          SnacksPickerPrompt = { bg = c.mantle, fg = c.pink, bold = true },
          SnacksPickerMatch = { fg = c.peach, bold = true },
          SnacksPickerDir = { fg = c.overlay2 },
          SnacksNotifierInfo = { bg = c.mantle, fg = c.text },
          SnacksNotifierBorderInfo = { bg = c.mantle, fg = c.blue },
          SnacksNotifierWarn = { bg = c.mantle, fg = c.text },
          SnacksNotifierBorderWarn = { bg = c.mantle, fg = c.yellow },
          SnacksNotifierError = { bg = c.mantle, fg = c.text },
          SnacksNotifierBorderError = { bg = c.mantle, fg = c.red },
          SnacksNotifierDebug = { bg = c.mantle, fg = c.text },
          SnacksNotifierBorderDebug = { bg = c.mantle, fg = c.peach },
          SnacksNotifierTrace = { bg = c.mantle, fg = c.text },
          SnacksNotifierBorderTrace = { bg = c.mantle, fg = c.mauve },

          -- Dashboard (crisp contrast over twilight wallpaper)
          SnacksDashboardHeader = { fg = c.lavender, bold = true },
          SnacksDashboardSpecial = { fg = c.subtext1, italic = true },
          SnacksDashboardDir = { fg = c.surface2 },
          SnacksDashboardIcon = { fg = c.mauve },
          SnacksDashboardDesc = { fg = c.text },
          SnacksDashboardKey = { fg = c.peach, bold = true },
          SnacksDashboardFooter = { fg = c.lavender, italic = true },

          -- Noice cmdline & popups
          NoiceCmdlinePopup = { bg = c.mantle, fg = c.text },
          NoiceCmdlinePopupBorder = { bg = c.mantle, fg = c.lavender },
          NoiceCmdlinePopupTitle = { bg = c.lavender, fg = c.crust, bold = true },
          NoiceCmdlinePopupBorderSearch = { bg = c.mantle, fg = c.peach },
          NoiceCmdlineIcon = { bg = c.mantle, fg = c.mauve },
          NoiceCmdlineIconSearch = { bg = c.mantle, fg = c.peach },
          NoicePopupmenu = { bg = c.mantle, fg = c.text },
          NoicePopupmenuBorder = { bg = c.mantle, fg = c.surface2 },
          NoiceConfirm = { bg = c.mantle, fg = c.text },
          NoiceConfirmBorder = { bg = c.mantle, fg = c.lavender },
          NoiceMini = { bg = c.mantle, fg = c.subtext1 },

          -- Which-Key, Lazy, Mason & Incline cards
          InclineNormal = { bg = "NONE" },
          InclineNormalNC = { bg = "NONE" },
          WhichKeyNormal = { bg = c.mantle, fg = c.text },
          WhichKey = { bg = c.mantle, fg = c.peach, bold = true },
          WhichKeyBorder = { bg = c.mantle, fg = c.lavender },
          WhichKeyTitle = { bg = c.lavender, fg = c.crust, bold = true },
          LazyNormal = { bg = c.mantle, fg = c.text },
          LazyBackdrop = { bg = c.crust },
          LazyButton = { bg = c.surface0, fg = c.subtext1 },
          LazyButtonActive = { bg = c.lavender, fg = c.crust, bold = true },
          LazyH1 = { bg = c.lavender, fg = c.crust, bold = true },
          LazyH2 = { fg = c.lavender, bold = true },
          MasonNormal = { bg = c.mantle, fg = c.text },
          MasonHeader = { bg = c.lavender, fg = c.crust, bold = true },
          MasonHighlightBlockBold = { bg = c.blue, fg = c.crust, bold = true },
        }
      end,
    },
  },
  {
    "LazyVim/LazyVim",
    opts = {
      colorscheme = "catppuccin-macchiato",
    },
  },
  {
    "nvim-lualine/lualine.nvim",
    opts = function(_, opts)
      local c = require("catppuccin.palettes").get_palette("macchiato")
      opts.options.theme = "catppuccin-macchiato"
      opts.options.component_separators = { left = "", right = "" }
      opts.options.section_separators = { left = "", right = "" }
      opts.sections.lualine_a = {
        { "mode", separator = { left = "", right = "" }, padding = { left = 1, right = 1 } },
      }
      -- Show active Python virtual environment when editing Python files.
      table.insert(opts.sections.lualine_x, {
        function()
          local venv = vim.env.VIRTUAL_ENV or vim.env.CONDA_DEFAULT_ENV
          if not venv or venv == "" then
            return ""
          end
          return " " .. vim.fn.fnamemodify(venv, ":t")
        end,
        cond = function()
          return vim.bo.filetype == "python" and ((vim.env.VIRTUAL_ENV or "") ~= "" or (vim.env.CONDA_DEFAULT_ENV or "") ~= "")
        end,
        color = { fg = c.teal },
      })
      -- Show attached LSP clients for the current buffer.
      table.insert(opts.sections.lualine_x, {
        function()
          local clients = vim.lsp.get_clients({ bufnr = 0 })
          if #clients == 0 then
            return ""
          end
          local names = {}
          for _, client in ipairs(clients) do
            if client.name ~= "copilot" and client.name ~= "null-ls" then
              names[#names + 1] = client.name
            end
          end
          if #names == 0 then
            return ""
          end
          return " " .. table.concat(names, ", ")
        end,
        color = { fg = c.lavender },
      })
      opts.sections.lualine_z = {
        {
          function()
            return " " .. os.date("%R")
          end,
          separator = { left = "", right = "" },
          padding = { left = 1, right = 1 },
        },
      }
    end,
  },
  {
    "akinsho/bufferline.nvim",
    opts = function(_, opts)
      opts.options = vim.tbl_deep_extend("force", opts.options or {}, {
        separator_style = "thin",
        indicator = { style = "underline" },
      })
      local ok, ctp_buf = pcall(require, "catppuccin.special.bufferline")
      if ok then
        local c = require("catppuccin.palettes").get_palette("macchiato")
        opts.highlights = ctp_buf.get_theme({
          styles = { "bold" },
          custom = {
            macchiato = {
              background = { fg = c.overlay2, bg = "NONE" },
              buffer_visible = { fg = c.subtext0, bg = "NONE" },
              buffer_selected = { fg = c.text, bg = "NONE", style = { "bold" } },
              indicator_selected = { fg = c.lavender, bg = "NONE" },
              separator = { fg = c.surface2, bg = "NONE" },
              separator_visible = { fg = c.surface2, bg = "NONE" },
              separator_selected = { fg = c.surface2, bg = "NONE" },
              close_button = { fg = c.overlay1, bg = "NONE" },
              close_button_visible = { fg = c.overlay2, bg = "NONE" },
              close_button_selected = { fg = c.red, bg = "NONE" },
            },
          },
        })
      end
    end,
  },
  {
    "mason-org/mason.nvim",
    opts = {
      ui = {
        border = border,
        width = 0.82,
        height = 0.8,
        backdrop = 60,
      },
    },
  },
  {
    "snacks.nvim",
    keys = {
      { "<leader>uz", function() Snacks.zen() end, desc = "Toggle Zen Mode" },
      { "<leader>uZ", function() Snacks.zen.zoom() end, desc = "Toggle Zoom" },
    },
    opts = function(_, opts)
      -- Layout children are arrays: copy complete presets before changing them.
      local presets = require("snacks.picker.config.layouts")
      local layouts = {}
      for _, name in ipairs({ "default", "vertical", "select", "sidebar", "ivy" }) do
        layouts[name] = vim.deepcopy(presets[name])
      end
      layouts.default.layout.backdrop = 60
      layouts.default.layout.width = 0.86
      layouts.default.layout.height = 0.8
      for _, i in ipairs({ 1, 2 }) do
        layouts.default.layout[i].border = border
        layouts.default.layout[i].title_pos = "center"
      end
      layouts.vertical.layout.backdrop = 60
      layouts.vertical.layout.border = border
      layouts.select.layout.backdrop = 60
      layouts.select.layout.border = border
      layouts.sidebar.layout.width = 32
      layouts.sidebar.layout.min_width = 32
      layouts.sidebar.layout[1].border = border
      layouts.ivy.layout.height = 0.42

      local ui = {
        dim = { enabled = true },
        zen = {
          toggled = { dim = true, git_signs = false, diagnostics = false },
        },
        styles = {
          notification = { border = border, wo = { winblend = 0 } },
          notification_history = { border = border, wo = { winblend = 0 } },
          input = { border = border, wo = { winblend = 0 } },
        },
        indent = { indent = { char = "│" }, scope = { char = "│" } },
        notifier = { margin = { top = 1, right = 1, bottom = 0 }, gap = 1 },
        picker = {
          layout = {
            preset = function()
              return vim.o.columns < 120 and "vertical" or "default"
            end,
          },
          layouts = layouts,
        },
        dashboard = {
          sections = function(self)
            return require("config.ascii-dashboard").sections(self)
          end,
        },
      }
      return vim.tbl_deep_extend("force", opts, ui)
    end,
  },
  {
    "folke/noice.nvim",
    opts = {
      presets = {
        lsp_doc_border = true,
      },
      views = {
        cmdline_popup = {
          border = { style = border, padding = { 0, 1 } },
          position = { row = "35%", col = "50%" },
          win_options = { winblend = 0 },
        },
        popupmenu = {
          border = { style = border, padding = { 0, 1 } },
          win_options = { winblend = 0 },
        },
        hover = {
          border = { style = border },
          win_options = { winblend = 0 },
        },
      },
    },
  },
  {
    "folke/which-key.nvim",
    opts = {
      win = {
        border = border,
        wo = { winblend = 0 },
      },
    },
  },
  {
    "saghen/blink.cmp",
    opts = {
      completion = {
        menu = {
          border = border,
          winblend = 0,
          draw = {
            columns = {
              { "kind_icon" },
              { "label", "label_description", gap = 1 },
              { "kind" },
              { "source_name" },
            },
          },
        },
        documentation = {
          auto_show_delay_ms = 100,
          window = { border = border, winblend = 0 },
        },
      },
      signature = { window = { border = border, winblend = 0 } },
    },
  },
  {
    "stevearc/aerial.nvim",
    optional = true,
    opts = { layout = { min_width = 28, max_width = { 36, 0.2 } } },
  },
}
