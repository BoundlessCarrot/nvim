local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"

if not vim.uv.fs_stat(lazypath) then
  vim.fn.system({
    "git",
    "clone",
    "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git",
    "--branch=stable",
    lazypath,
  })
end
vim.opt.rtp:prepend(lazypath)

-- Make user-installed toolchains visible to Neovim even when it isn't started
-- from a login shell (tree-sitter CLI from cargo, ocaml-lsp from opam).
for _, dir in ipairs({ "~/.cargo/bin", "~/.opam/default/bin" }) do
  dir = vim.fn.expand(dir)
  if vim.uv.fs_stat(dir) and not vim.env.PATH:find(dir, 1, true) then
    vim.env.PATH = dir .. ":" .. vim.env.PATH
  end
end

require("lazy").setup({ import = "plugins" }, {
  install = {
    missing = true,
    colorscheme = { "gruvbox-material", "habamax" },
  },
  checker = {
    enabled = true,
    notify = false,
  },
  change_detection = {
    enabled = true,
    notify = false,
  },
  performance = {
    rtp = {
      disabled_plugins = {
        "gzip",
        "tarPlugin",
        "tohtml",
        "tutor",
        "zipPlugin",
      },
    },
  },
})
