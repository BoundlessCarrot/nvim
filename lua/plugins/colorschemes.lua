-- Colorscheme: gruvbox-material, following the system light/dark setting
return {
  {
    "sainnhe/gruvbox-material",
    lazy = false,
    priority = 1000,
    config = function()
      vim.g.gruvbox_material_foreground = "mix"
      vim.g.gruvbox_material_background = "hard"
      vim.g.gruvbox_material_ui_contrast = "high"
      vim.g.gruvbox_material_float_style = "bright"
      vim.g.gruvbox_material_statusline_style = "mix"
      vim.g.gruvbox_material_cursor = "auto"
      vim.cmd.colorscheme("gruvbox-material")
    end,
  },
  {
    "f-person/auto-dark-mode.nvim",
    event = "VeryLazy",
    opts = {
      update_interval = 1000,
      set_dark_mode = function()
        vim.o.background = "dark"
        vim.g.gruvbox_material_background = "hard"
        vim.cmd.colorscheme("gruvbox-material")
      end,
      set_light_mode = function()
        vim.o.background = "light"
        vim.g.gruvbox_material_background = "soft"
        vim.cmd.colorscheme("gruvbox-material")
      end,
    },
  },
}
