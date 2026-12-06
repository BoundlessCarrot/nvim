-- Editor: motion, text objects, pairs, statusline, sessions, replace, misc
return {
  {
    "folke/flash.nvim",
    event = "VeryLazy",
    opts = {},
    -- stylua: ignore
    keys = {
      { "s",     mode = { "n", "x", "o" }, function() require("flash").jump() end,              desc = "Flash" },
      { "S",     mode = { "n", "x", "o" }, function() require("flash").treesitter() end,        desc = "Flash treesitter" },
      { "r",     mode = "o",               function() require("flash").remote() end,            desc = "Remote flash" },
      { "R",     mode = { "o", "x" },      function() require("flash").treesitter_search() end, desc = "Treesitter search" },
      { "<c-s>", mode = { "c" },           function() require("flash").toggle() end,            desc = "Toggle flash search" },
    },
  },

  {
    "echasnovski/mini.nvim",
    config = function()
      require("mini.ai").setup({ n_lines = 500 })
      -- Under `gs` so it doesn't fight with flash on `s`:
      -- gsa{motion}{char} add, gsd{char} delete, gsr{old}{new} replace
      require("mini.surround").setup({
        mappings = {
          add = "gsa",
          delete = "gsd",
          find = "gsf",
          find_left = "gsF",
          highlight = "gsh",
          replace = "gsr",
          update_n_lines = "gsn",
        },
      })
      require("mini.pairs").setup()
      require("mini.icons").setup()
      local statusline = require("mini.statusline")
      statusline.setup({ use_icons = true })
      ---@diagnostic disable-next-line: duplicate-set-field
      statusline.section_location = function()
        return "%2l:%-2v"
      end
    end,
  },

  { "folke/persistence.nvim", event = "BufReadPre", opts = {} },

  -- Project-wide search & replace
  { "MagicDuck/grug-far.nvim", cmd = "GrugFar", opts = {} },

  -- Local plugin: floating find & replace for the current buffer
  {
    dir = vim.fn.stdpath("config") .. "/local-plugins/find-replace.nvim",
    name = "find-replace.nvim",
    cmd = "FindReplace",
    opts = {},
  },

  { "okuuva/auto-save.nvim", event = { "InsertLeave", "TextChanged" }, opts = {} },
  { "tiagovla/scope.nvim", event = "VeryLazy", opts = {} },
  { "stevearc/stickybuf.nvim", opts = {} },
}
