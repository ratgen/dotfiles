-- Formatting (conform.nvim) and linting (nvim-lint)

return {
  {
    "stevearc/conform.nvim",
    cmd = "ConformInfo",
    keys = {
      {
        "<leader>e",
        function()
          require("conform").format({
            lsp_format = "fallback",
            filter = function(client) return client.name ~= "ts_ls" end,
          })
        end,
        mode = { "n", "x" },
        desc = "Format",
      },
    },
    opts = {
      formatters_by_ft = {
        sql = { "sqlfluff" },
        dart = { "dart_format" },
      },
      formatters = {
        sqlfluff = {
          args = { "fix", "--dialect", "postgres", "-" },
          -- Format even without a .sqlfluff/pyproject.toml in the project
          require_cwd = false,
        },
      },
    },
  },

  {
    "mfussenegger/nvim-lint",
    -- BufReadPre so the BufReadPost autocmd below exists for the first buffer
    event = { "BufReadPre", "BufNewFile" },
    config = function()
      local lint = require("lint")

      lint.linters_by_ft = {
        sql = { "sqlfluff" },
        gitcommit = { "commitlint" },
        json = { "jsonlint" },
      }

      lint.linters.sqlfluff.args = { "lint", "--format=json", "--dialect", "postgres", "-" }

      vim.api.nvim_create_autocmd({ "BufReadPost", "BufWritePost", "InsertLeave" }, {
        group = vim.api.nvim_create_augroup("nvim_lint", { clear = true }),
        callback = function() lint.try_lint() end,
      })
    end,
  },
}
