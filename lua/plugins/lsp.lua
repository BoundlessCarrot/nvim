-- LSP: native vim.lsp.config/enable with nvim-lspconfig providing server defaults.
-- Mason installs the tools; OCaml's server comes from opam (`opam install ocaml-lsp-server ocamlformat`).

-- Servers to enable, by lspconfig name. Each is enabled only if its binary exists.
local servers = {
  pyright = {},
  ruff = {},
  gopls = {
    settings = {
      gopls = {
        gofumpt = false,
        staticcheck = true,
        analyses = { unusedparams = true, unusedwrite = true },
      },
    },
  },
  zls = {},
  ocamllsp = {},
  marksman = {},
  lua_ls = {
    settings = {
      Lua = {
        diagnostics = { disable = { "missing-fields" } },
        telemetry = { enable = false },
      },
    },
  },
  bashls = {},
  jsonls = {},
  yamlls = {},
}

-- Mason package names to auto-install (LSPs, formatters, linters)
local mason_tools = {
  "pyright", "ruff", "black", "isort", "mypy",
  "gopls", "goimports", "golangci-lint",
  "zls",
  "marksman", "markdownlint", "prettier",
  "lua-language-server", "stylua",
  "bash-language-server", "shfmt", "shellcheck",
  "json-lsp", "yaml-language-server",
}

return {
  {
    "mason-org/mason.nvim",
    lazy = false, -- puts mason's bin dir on PATH before any server starts
    cmd = "Mason",
    opts = {},
  },

  {
    "WhoIsSethDaniel/mason-tool-installer.nvim",
    event = "VeryLazy",
    dependencies = { "mason-org/mason.nvim" },
    opts = { ensure_installed = mason_tools },
  },

  {
    "neovim/nvim-lspconfig",
    event = { "BufReadPre", "BufNewFile" },
    dependencies = { "mason-org/mason.nvim", "saghen/blink.cmp" },
    config = function()
      vim.diagnostic.config({
        virtual_text = true,
        underline = true,
        severity_sort = true,
        float = { border = "rounded", source = true },
        signs = {
          text = {
            [vim.diagnostic.severity.ERROR] = "󰅚 ",
            [vim.diagnostic.severity.WARN] = "󰀪 ",
            [vim.diagnostic.severity.INFO] = "󰋽 ",
            [vim.diagnostic.severity.HINT] = "󰌶 ",
          },
        },
      })

      vim.lsp.config("*", { capabilities = require("blink.cmp").get_lsp_capabilities() })

      for name, cfg in pairs(servers) do
        vim.lsp.config(name, cfg)
        local cmd = vim.lsp.config[name] and vim.lsp.config[name].cmd
        if type(cmd) == "function" or (type(cmd) == "table" and vim.fn.executable(cmd[1]) == 1) then
          vim.lsp.enable(name)
        end
      end

      -- Let ruff handle linting/imports, pyright handle hover/types
      vim.api.nvim_create_autocmd("LspAttach", {
        group = vim.api.nvim_create_augroup("lsp_attach", { clear = true }),
        callback = function(args)
          local client = vim.lsp.get_client_by_id(args.data.client_id)
          if client and client.name == "ruff" then
            client.server_capabilities.hoverProvider = false
          end
        end,
      })
    end,
  },
}
