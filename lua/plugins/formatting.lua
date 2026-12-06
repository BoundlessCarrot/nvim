-- Formatting (conform.nvim). Format with <leader>lf, or automatically on save.
return {
  "stevearc/conform.nvim",
  event = { "BufWritePre" },
  cmd = { "ConformInfo" },
  opts = {
    formatters_by_ft = {
      python = { "isort", "black" },
      go = { "goimports", "gofmt" },
      zig = { "zigfmt" },
      ocaml = { "ocamlformat" },
      markdown = { "prettier" },
      lua = { "stylua" },
      sh = { "shfmt" },
      bash = { "shfmt" },
      json = { "prettier" },
      jsonc = { "prettier" },
      yaml = { "prettier" },
    },
    default_format_opts = { lsp_format = "fallback" },
    format_on_save = { timeout_ms = 500, lsp_format = "fallback" },
  },
  init = function()
    vim.o.formatexpr = "v:lua.require'conform'.formatexpr()"
  end,
}
