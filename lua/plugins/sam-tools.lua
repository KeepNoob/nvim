return {
  {
    "snacks.nvim",
    opts = { picker = { db = { sqlite3_path = "/lib/x86_64-linux-gnu/libsqlite3.so.0" } } },
  },
  {
    "stevearc/overseer.nvim",
    lazy = true,
    cmd = { "OverseerRun", "OverseerToggle", "OverseerOpen", "OverseerClose", "OverseerTaskAction" },
    opts = { dap = false },
    -- Keep existing Neotest/DAP runners; tasks remain available independently.
    keys = {
      { "<leader>jo", "<cmd>OverseerRun<cr>", desc = "Run Task" },
      { "<leader>jO", "<cmd>OverseerToggle!<cr>", desc = "Task List" },
      { "<leader>jt", "<cmd>OverseerTaskAction<cr>", desc = "Task Actions" },
    },
  },
}
