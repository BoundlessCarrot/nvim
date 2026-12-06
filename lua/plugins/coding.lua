-- Coding: completion, treesitter, lua dev
return {
  {
    "saghen/blink.cmp",
    version = "*",
    event = { "InsertEnter", "CmdlineEnter" },
    opts = {
      -- "enter" preset: <CR> accepts the selected item, <C-n>/<C-p> or arrows move,
      -- <Tab>/<S-Tab> jump through snippet placeholders.
      keymap = { preset = "enter" },
      appearance = { nerd_font_variant = "normal" },
      signature = { enabled = true },
      sources = {
        default = { "lazydev", "lsp", "path", "buffer", "snippets" },
        providers = {
          lazydev = { name = "LazyDev", module = "lazydev.integrations.blink", score_offset = 100 },
        },
      },
      cmdline = { enabled = false },
      completion = {
        menu = {
          border = "rounded",
          scrollbar = false,
          draw = {
            columns = { { "kind_icon" }, { "label", "label_description", gap = 1 }, { "kind" }, { "source_name" } },
          },
        },
        documentation = {
          auto_show = true,
          auto_show_delay_ms = 500,
          window = { border = "rounded", scrollbar = false },
        },
      },
    },
  },

  -- nvim-treesitter `main` branch (the old `master` branch doesn't support Neovim 0.12).
  -- Parsers are compiled with the tree-sitter CLI (installed in ~/.cargo/bin).
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    lazy = false,
    build = ":TSUpdate",
    config = function()
      require("nvim-treesitter").install({
        -- your languages
        "python", "go", "gomod", "gosum", "gowork", "zig", "ocaml", "ocaml_interface",
        "markdown", "markdown_inline",
        -- config / tooling
        "bash", "c", "diff", "gitcommit", "git_rebase", "json", "lua", "luadoc", "query",
        "regex", "toml", "vim", "vimdoc", "yaml",
      })
      vim.api.nvim_create_autocmd("FileType", {
        group = vim.api.nvim_create_augroup("treesitter_start", { clear = true }),
        callback = function(ev)
          if pcall(vim.treesitter.start, ev.buf) then
            vim.bo[ev.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
          end
        end,
      })
    end,
  },

  {
    "folke/lazydev.nvim",
    ft = "lua",
    opts = {
      library = {
        { path = "${3rd}/luv/library", words = { "vim%.uv" } },
        { path = "snacks.nvim", words = { "Snacks" } },
      },
    },
  },
}
