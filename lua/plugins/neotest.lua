local excluded = {
  [".git"] = true,
  [".venv"] = true,
  ["node_modules"] = true,
  ["__pycache__"] = true,
  [".mypy_cache"] = true,
  [".pytest_cache"] = true,
  [".ruff_cache"] = true,
  [".tox"] = true,
}

return {
  {
    "nvim-neotest/neotest",
    optional = true,
    opts = {
      discovery = {
        -- Limit discovery parsing, independently of test execution concurrency.
        concurrent = vim.fn.has("mac") == 1 and 4 or 8,
        filter_dir = function(name)
          return not excluded[name]
        end,
      },
    },
  },
}
