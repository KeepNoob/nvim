local M = {}

function M.setup()
  if M.timer then
    return
  end
  local uv = vim.uv or vim.loop
  local path = vim.fn.stdpath("log") .. "/lsp.log"
  local script = vim.fn.stdpath("config") .. "/scripts/lsp-log-rotate.py"
  local running, warned = false, false
  local function check()
    local info = uv.fs_stat(path)
    if running or not info or info.size < 10 * 1024 * 1024 then
      return
    end
    running = true
    vim.system({ "/usr/bin/python3", script, path }, { text = true }, function(result)
      running = false
      if result.code ~= 0 and not warned then
        warned = true
        vim.schedule(function()
          vim.notify("LSP log rotation failed: " .. (result.stderr or ""), vim.log.levels.WARN)
        end)
      end
    end)
  end
  local group = vim.api.nvim_create_augroup("user_lsp_log_rotation", { clear = true })
  M.timer = assert(uv.new_timer())
  M.timer:start(60000, 60000, vim.schedule_wrap(check))
  M.timer:unref()
  vim.api.nvim_create_autocmd("VimEnter", { group = group, once = true, callback = check })
  vim.api.nvim_create_autocmd("VimLeavePre", {
    group = group,
    once = true,
    callback = function()
      M.timer:stop()
      M.timer:close()
      M.timer = nil
    end,
  })
end

return M
