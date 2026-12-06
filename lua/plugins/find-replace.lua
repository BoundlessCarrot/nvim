-- Local plugin: floating find & replace for the current buffer
return {
  {
    dir = vim.fn.stdpath("config") .. "/local-plugins/find-replace.nvim",
    name = "find-replace.nvim",
    cmd = "FindReplace",
    keys = {
      {
        "<leader>r",
        function() require("find-replace").open() end,
        mode = { "n", "x" },
        desc = "Find & replace in buffer",
      },
    },
    opts = {},
  },
}
