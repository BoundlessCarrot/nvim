-- Linting (nvim-lint) for things the language servers don't cover.
-- Python linting comes from the ruff LSP; Zig/OCaml diagnostics come from zls/ocamllsp.
return {
  "mfussenegger/nvim-lint",
  event = { "BufReadPost", "BufNewFile", "BufWritePost" },
  config = function()
    local lint = require("lint")
    lint.linters_by_ft = {
      python = { "mypy" },
      go = { "golangcilint" },
      markdown = { "markdownlint" },
      sh = { "shellcheck" },
    }

    vim.api.nvim_create_autocmd({ "BufReadPost", "BufWritePost", "InsertLeave" }, {
      group = vim.api.nvim_create_augroup("nvim_lint", { clear = true }),
      callback = function()
        -- Only run linters that are actually installed
        local names = vim.tbl_filter(function(name)
          local linter = lint.linters[name]
          if type(linter) == "function" then
            linter = linter()
          end
          local cmd = linter and linter.cmd
          if type(cmd) == "function" then
            cmd = cmd()
          end
          return type(cmd) == "string" and vim.fn.executable(cmd) == 1
        end, lint.linters_by_ft[vim.bo.filetype] or {})
        if #names > 0 then
          lint.try_lint(names)
        end
      end,
    })
  end,
}
