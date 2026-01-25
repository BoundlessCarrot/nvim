-- ============================================================================
-- Leader Keys
-- ============================================================================
vim.g.mapleader = " " -- Set space as the leader key for custom mappings
vim.g.maplocalleader = " " -- Set space as the local leader key for buffer-local mappings

-- ============================================================================
-- Disable Built-in Plugins
-- ============================================================================
vim.g.loaded_netrw = 1 -- Disable netrw file explorer (using a different file explorer)
vim.g.loaded_netrwPlugin = 1 -- Disable netrw plugin component

-- ============================================================================
-- Disable Providers (silence health check warnings)
-- ============================================================================
vim.g.loaded_node_provider = 0 -- Disable Node.js provider
vim.g.loaded_perl_provider = 0 -- Disable Perl provider
vim.g.loaded_python3_provider = 0 -- Disable Python 3 provider
vim.g.loaded_ruby_provider = 0 -- Disable Ruby provider

-- ============================================================================
-- Editor Behavior
-- ============================================================================
vim.opt.mouse = "a" -- Enable mouse support in all modes
vim.opt.clipboard = "unnamedplus" -- Use system clipboard for all yank/paste operations
vim.opt.undofile = true -- Persist undo history to disk between sessions
vim.opt.undodir = vim.fn.stdpath("data") .. "/undo" -- Directory to store undo files
vim.opt.updatetime = 100 -- Time in ms before CursorHold event triggers (affects plugins)
vim.opt.timeoutlen = 1000 -- Time in ms to wait for a mapped key sequence to complete
vim.opt.confirm = true -- Prompt for confirmation instead of failing on unsaved changes
vim.opt.autoread = true -- Automatically reload files changed outside of Neovim

-- ============================================================================
-- UI/Display
-- ============================================================================
vim.opt.termguicolors = true -- Enable 24-bit RGB colors in the terminal
vim.opt.number = true -- Show absolute line numbers
vim.opt.relativenumber = false -- Set relative numbered lines
vim.opt.numberwidth = 4 -- Set number column width to 2 {default 4}
vim.opt.signcolumn = "yes" -- Always show the sign column, otherwise it would shift the text each time
vim.opt.cursorline = false -- Highlight the current line
vim.opt.wrap = true -- Display lines as one long line
vim.opt.breakindent = true -- Wrap lines with indent
vim.opt.showmode = false -- We don't need to see things like -- INSERT -- anymore
vim.opt.showcmd = false -- Don't show the command in the last line
vim.opt.ruler = false -- Don't show the ruler
vim.opt.showtabline = 1 -- Always show tabs
vim.opt.cmdheight = 1 -- More space in the neovim command line for displaying messages
vim.opt.pumheight = 10 -- Pop up menu height
vim.opt.fillchars = { eob = " " } -- Change the character at the end of buffer
vim.opt.scrolloff = 8 -- Makes sure there are always eight lines of context
vim.opt.sidescrolloff = 8 -- Makes sure there are always eight lines of context
vim.o.winborder = "rounded" -- Use rounded borders for floating windows

-- ============================================================================
-- Search
-- ============================================================================
vim.opt.hlsearch = true -- Highlight all search matches
vim.opt.incsearch = true -- Show search matches as you type
vim.opt.ignorecase = true -- Ignore case in search patterns
vim.opt.smartcase = true -- Override ignorecase if pattern contains uppercase

-- ============================================================================
-- Indentation
-- ============================================================================
vim.opt.expandtab = true -- Convert tabs to spaces
vim.opt.shiftwidth = 4 -- The number of spaces inserted for each indentation
vim.opt.smartindent = true -- Make indenting smarter again

-- ============================================================================
-- Splits
-- ============================================================================
vim.opt.splitbelow = true -- Open horizontal splits below current window
vim.opt.splitright = true -- Open vertical splits to the right of current window

-- ============================================================================
-- Files
-- ============================================================================
vim.opt.fileencoding = "utf-8" -- File encoding for new files
vim.opt.backup = false -- Don't create backup files before overwriting
vim.opt.writebackup = false -- Don't create backup while editing
vim.opt.swapfile = false -- Don't create swap files

-- ============================================================================
-- Completion
-- ============================================================================
vim.opt.completeopt = { "menuone", "noselect" } -- Mostly just for cmp
vim.opt.conceallevel = 0 -- So that `` is visible in markdown files

-- ============================================================================
-- Folding
-- ============================================================================
vim.opt.foldmethod = "expr" -- Use expression-based folding (Treesitter/LSP)
-- Custom foldexpr that tries LSP first, then falls back to Treesitter
vim.opt.foldexpr = "v:lua.require('core.utils').foldexpr()"
vim.opt.foldenable = true -- Enable folding
vim.opt.foldlevel = 99 -- Start with all folds open (0 = all closed, 99 = all open)
vim.opt.foldnestmax = 3 -- Maximum fold nesting level
vim.opt.foldminlines = 1 -- Minimum lines to fold (fold single-line blocks)

-- ============================================================================
-- Other
-- ============================================================================
vim.opt.title = true -- Set the title of window to the value of the titlestring
vim.opt.guifont = "monospace:h17" -- The font used in graphical neovim applications

-- ============================================================================
-- Diagnostics
-- ============================================================================
vim.diagnostic.config({ virtual_text = true })

-- ============================================================================
-- Spell
-- ============================================================================
vim.g.spellfile_URL = "https://ftp.nluug.nl/vim/runtime/spell/"

-- ============================================================================
-- Filetype Detection
-- ============================================================================
vim.filetype.add({
  extension = {
    env = "dotenv", -- Treat .env extension as dotenv filetype
  },
  filename = {
    [".env"] = "dotenv", -- Treat .env file as dotenv filetype
    ["env"] = "dotenv", -- Treat env file as dotenv filetype
  },
  pattern = {
    ["[jt]sconfig.*.json"] = "jsonc", -- Treat tsconfig/jsconfig files as JSONC (allows comments)
    ["%.env%.[%w_.-]+"] = "dotenv", -- Treat .env.* files as dotenv filetype
  },
})
