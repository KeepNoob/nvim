-- Autocmds are automatically loaded on the VeryLazy event
-- Default autocmds that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/autocmds.lua
--
-- Add any additional autocmds here
-- with `vim.api.nvim_create_autocmd`
--
-- Or remove existing autocmds by their group name (which is prefixed with `lazyvim_` for the defaults)
-- e.g. vim.api.nvim_del_augroup_by_name("lazyvim_wrap_spell")

if vim.g.vscode then
  return
end

local ui_group = vim.api.nvim_create_augroup("user_ui_ux", { clear = true })

-- Show cursorline only in the active window to make split focus obvious over wallpaper.
vim.api.nvim_create_autocmd({ "WinEnter", "BufEnter", "InsertLeave" }, {
  group = ui_group,
  callback = function()
    if vim.bo.buftype == "" and vim.bo.filetype ~= "snacks_dashboard" then
      vim.wo.cursorline = true
    end
  end,
})
vim.api.nvim_create_autocmd({ "WinLeave", "InsertEnter" }, {
  group = ui_group,
  callback = function()
    vim.wo.cursorline = false
  end,
})

-- Hide the block cursor while viewing the Snacks dashboard.
local saved_guicursor
vim.api.nvim_create_autocmd("FileType", {
  group = ui_group,
  pattern = "snacks_dashboard",
  callback = function(ev)
    vim.wo.cursorline = false
    local function hide()
      if not saved_guicursor then
        saved_guicursor = vim.o.guicursor
      end
      vim.api.nvim_set_hl(0, "DashboardHiddenCursor", { blend = 100, nocombine = true })
      if not vim.o.guicursor:find("DashboardHiddenCursor", 1, true) then
        vim.opt.guicursor:append("a:DashboardHiddenCursor/DashboardHiddenCursor")
      end
    end
    local function restore()
      if saved_guicursor then
        vim.o.guicursor = saved_guicursor
        saved_guicursor = nil
      end
    end
    hide()
    vim.api.nvim_create_autocmd({ "BufLeave", "WinLeave", "VimLeavePre" }, {
      group = ui_group,
      buffer = ev.buf,
      callback = restore,
    })
    vim.api.nvim_create_autocmd({ "BufEnter", "WinEnter" }, {
      group = ui_group,
      buffer = ev.buf,
      callback = hide,
    })
  end,
})
