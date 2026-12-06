-- UI: which-key, LSP progress, markdown rendering, diagnostics list
return {
  {
    "folke/which-key.nvim",
    event = "VeryLazy",
    opts = {
      preset = "helix",
      delay = 250,
      icons = { mappings = false, rules = false, breadcrumb = "»", separator = "→", group = "+" },
      win = { border = "rounded", padding = { 1, 2 } },
      -- Groups only; the mappings themselves are in lua/core/keymaps.lua
      spec = {
        { "<leader>g", group = "Git" },
        { "<leader>l", group = "LSP" },
        { "<leader>s", group = "Search" },
        { "<leader>u", group = "UI" },
        { "<leader>i", group = "Sessions" },
        { "<leader>r", group = "Replace" },
        { "<leader>T", group = "Todo" },
        { "<leader>C", group = "Calls" },
        { "[", group = "Prev" },
        { "]", group = "Next" },
        { "g", group = "Goto" },
        { "gs", group = "Surround" },
      },
    },
    keys = {
      { "<leader>?", function() require("which-key").show({ global = false }) end, desc = "Buffer keymaps" },
    },
  },

  {
    "j-hui/fidget.nvim",
    event = "LspAttach",
    opts = { notification = { window = { winblend = 0 } } },
  },

  {
    "MeanderingProgrammer/render-markdown.nvim",
    ft = { "markdown" },
    cmd = "RenderMarkdown",
    dependencies = { "nvim-treesitter/nvim-treesitter", "echasnovski/mini.nvim" },
    opts = {
      heading = { sign = false, icons = { "# ", "## ", "### ", "#### ", "##### ", "###### " } },
      code = { sign = false, style = "full", left_pad = 1, right_pad = 1, border = "thin" },
      bullet = { icons = { "●", "○", "◆", "◇" } },
      checkbox = { unchecked = { icon = "☐ " }, checked = { icon = "☑ " } },
      pipe_table = { style = "full" },
    },
  },

  {
    "folke/trouble.nvim",
    cmd = "Trouble",
    opts = {},
  },

  {
    "folke/todo-comments.nvim",
    event = { "BufReadPost", "BufNewFile" },
    opts = {},
  },
}
