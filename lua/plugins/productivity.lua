return {
  {
    "stevearc/quicker.nvim",
    ft = "qf",
    keys = {
      { "<leader>jq", function() require("quicker").toggle({ focus = true }) end, desc = "Editable Quickfix" },
      { "<leader>jl", function() require("quicker").toggle({ loclist = true, focus = true }) end, desc = "Editable Location List" },
    },
    opts = { highlight = { load_buffers = false } },
  },
  {
    "esmuellert/codediff.nvim",
    cmd = "CodeDiff",
    build = ":CodeDiff install",
    keys = { { "<leader>jd", "<cmd>CodeDiff<cr>", desc = "Review Changes (CodeDiff)" } },
  },
  {
    "nvim-mini/mini.splitjoin",
    vscode = true,
    keys = { { "<leader>js", mode = { "n", "x" }, desc = "Split/Join Arguments" } },
    opts = { mappings = { toggle = "<leader>js", split = "", join = "" } },
  },
  {
    "nvim-mini/mini.align",
    vscode = true,
    keys = {
      { "<leader>ja", mode = { "n", "x" }, desc = "Align Text" },
      { "<leader>jA", mode = { "n", "x" }, desc = "Align Text with Preview" },
    },
    opts = { mappings = { start = "<leader>ja", start_with_preview = "<leader>jA" } },
  },
  {
    "danymat/neogen",
    optional = true,
    keys = { { "<leader>jn", "<cmd>Neogen<cr>", desc = "Generate Documentation" } },
  },
  {
    "folke/which-key.nvim",
    optional = true,
    opts = { spec = { { "<leader>j", group = "extra tools" } } },
  },
}
