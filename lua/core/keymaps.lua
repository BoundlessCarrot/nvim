-- All keymaps live here. Layout follows the old which-key/defaults.lua:
--   <leader>X  = single-key actions        <leader>gX = Git
--   <leader>lX = LSP / diagnostics         <leader>sX = Search
--   <leader>uX = UI toggles                <leader>iX = Sessions
--   <leader>rX = Replace                   <leader>TX = Todo
--   <leader>CX = Call hierarchy
-- Group names for which-key are declared in lua/plugins/ui.lua.
--
-- Plugin calls are wrapped in functions, so lazy-loaded plugins load on first use.

local map = vim.keymap.set
local utils = require("core.utils")

-- ════════════════════════════════════════════════════════════════════════════
-- Editing / movement (non-leader)
-- ════════════════════════════════════════════════════════════════════════════

-- Keep cursor centered when scrolling / searching
map("n", "<C-d>", "<C-d>zz", { desc = "Scroll down (centered)" })
map("n", "<C-u>", "<C-u>zz", { desc = "Scroll up (centered)" })
map("n", "n", "nzzzv", { desc = "Next match (centered)" })
map("n", "N", "Nzzzv", { desc = "Prev match (centered)" })
map("n", "*", "*zzzv", { desc = "Search word (centered)" })
map("n", "#", "#zzzv", { desc = "Search word back (centered)" })
map("n", "g*", "g*zz", { desc = "Search partial word (centered)" })
map("n", "g#", "g#zz", { desc = "Search partial word back (centered)" })

-- Move selected lines
map("v", "J", ":m '>+1<CR>gv=gv", { silent = true, desc = "Move lines down" })
map("v", "K", ":m '<-2<CR>gv=gv", { silent = true, desc = "Move lines up" })

-- Wrapped-line aware j/k (counts still jump real lines)
map("n", "j", "v:count == 0 ? 'gj' : 'j'", { expr = true, desc = "Down" })
map("n", "k", "v:count == 0 ? 'gk' : 'k'", { expr = true, desc = "Up" })

-- Start / end of line
map({ "n", "x", "o" }, "H", "^", { desc = "Start of line" })
map({ "n", "x", "o" }, "L", "g_", { desc = "End of line" })

-- Stay in visual mode when indenting
map("v", "<", "<gv")
map("v", ">", ">gv")

-- Paste over selection without yanking it
map("v", "p", '"_dp')
map("v", "P", '"_dP')

-- Exit insert
map("i", "jj", "<Esc>")
map("i", "jk", "<Esc>")

-- <CR> = change word, <BS> = change inside (only in normal file buffers,
-- so <CR> still works in quickfix, help, pickers, etc.)
map("n", "<CR>", function()
  return vim.bo.buftype == "" and vim.bo.modifiable and "ciw" or "<CR>"
end, { expr = true, desc = "Change word" })
map("n", "<BS>", function()
  return vim.bo.buftype == "" and vim.bo.modifiable and "ci" or "<BS>"
end, { expr = true, desc = "Change inside…" })

-- Split line at cursor (opposite of J)
map("n", "X", ":keeppatterns substitute/\\s*\\%#\\s*/\\r/e <bar> normal! ==^<cr>", { silent = true, desc = "Split line" })

-- Yanking
map("n", "YY", "va{Vy", { desc = "Yank {} block" })
map("n", "ya", "<cmd>%y+<cr>", { desc = "Yank all" })
map("n", "yp", "<cmd>let @+=@%<cr>", { desc = "Yank path" })

-- Select all
map("n", "<C-a>", "ggVG", { desc = "Select all" })

-- Save / new file next to current one
map({ "n", "i", "x" }, "<C-s>", "<cmd>w<cr><Esc>", { desc = "Save" })
map("n", "<C-n>", ":w %:h/", { desc = "Write new file in current dir" })

-- Go: jump between file and its test
map("n", "<C-p>", utils.toggle_go_test, { desc = "Toggle Go test file" })

-- Clear search highlight
map("n", "<Esc>", "<cmd>nohlsearch<cr><Esc>", { silent = true })

-- ════════════════════════════════════════════════════════════════════════════
-- Buffers / windows / terminal
-- ════════════════════════════════════════════════════════════════════════════

map("n", "<Right>", "<cmd>bnext<cr>", { desc = "Next buffer" })
map("n", "<Left>", "<cmd>bprevious<cr>", { desc = "Prev buffer" })
map("n", "Q", function() Snacks.bufdelete() end, { desc = "Delete buffer" })

map("n", "<C-h>", "<C-w>h", { desc = "Window left" })
map("n", "<C-j>", "<C-w>j", { desc = "Window down" })
map("n", "<C-k>", "<C-w>k", { desc = "Window up" })
map("n", "<C-l>", "<C-w>l", { desc = "Window right" })

map("n", "+", "<cmd>vertical resize +5<cr>", { desc = "Wider" })
map("n", "_", "<cmd>vertical resize -5<cr>", { desc = "Narrower" })
map("n", "=", "<cmd>resize +5<cr>", { desc = "Taller" })
map("n", "-", "<cmd>resize -5<cr>", { desc = "Shorter" })

map({ "n", "t" }, "<C-t>", function() Snacks.terminal() end, { desc = "Terminal" })
map("t", "<Esc><Esc>", "<C-\\><C-n>", { desc = "Exit terminal mode" })

-- ════════════════════════════════════════════════════════════════════════════
-- Goto (LSP)
-- ════════════════════════════════════════════════════════════════════════════

map("n", "gd", function() Snacks.picker.lsp_definitions() end, { desc = "Goto definition" })
map("n", "gD", function() Snacks.picker.lsp_declarations() end, { desc = "Goto declaration" })
map("n", "gi", function() Snacks.picker.lsp_implementations() end, { desc = "Goto implementation" })
map("n", "go", function() Snacks.picker.lsp_type_definitions() end, { desc = "Goto type definition" })
map("n", "gr", function() Snacks.picker.lsp_references() end, { nowait = true, desc = "Goto references" })
map("n", "gl", vim.diagnostic.open_float, { desc = "Line diagnostics" })
map("n", "K", function() vim.lsp.buf.hover({ border = "rounded", max_width = 120 }) end, { desc = "Hover" })
map("i", "<C-k>", vim.lsp.buf.signature_help, { desc = "Signature help" })
map("n", "[d", function() vim.diagnostic.jump({ count = -1, float = true }) end, { desc = "Prev diagnostic" })
map("n", "]d", function() vim.diagnostic.jump({ count = 1, float = true }) end, { desc = "Next diagnostic" })
map({ "n", "t" }, "]]", function() Snacks.words.jump(vim.v.count1) end, { desc = "Next reference" })
map({ "n", "t" }, "[[", function() Snacks.words.jump(-vim.v.count1) end, { desc = "Prev reference" })
map("n", "]h", function() require("gitsigns").nav_hunk("next") end, { desc = "Next hunk" })
map("n", "[h", function() require("gitsigns").nav_hunk("prev") end, { desc = "Prev hunk" })

-- ════════════════════════════════════════════════════════════════════════════
-- Leader: single-key actions
-- ════════════════════════════════════════════════════════════════════════════

map("n", "<leader>;", function() Snacks.dashboard() end, { desc = "Dashboard" })
map("n", "<leader>w", "<cmd>w!<cr>", { desc = "Save" })
map("n", "<leader>W", "<cmd>noautocmd w<cr>", { desc = "Save without formatting" })
map("n", "<leader>q", "<cmd>confirm q<cr>", { desc = "Quit" })
map("n", "<leader>Q", "<cmd>confirm qa<cr>", { desc = "Quit all" })
map("n", "<leader>h", "<cmd>nohlsearch<cr>", { desc = "No highlight" })
map("n", "<leader>f", utils.git_or_files, { desc = "Find files (root)" })
map("n", "<leader>o", function() Snacks.picker.buffers() end, { desc = "Open buffer" })
map("n", "<leader>p", function() Snacks.picker.lsp_symbols() end, { desc = "Document symbols" })
map("n", "<leader>P", function() Snacks.picker.lsp_workspace_symbols() end, { desc = "Workspace symbols" })
map("n", "<leader>m", function() Snacks.picker.git_status() end, { desc = "Modified files" })
map("n", "<leader>v", "<cmd>vsplit | lua vim.lsp.buf.definition()<cr>", { desc = "Definition in vsplit" })
map("n", "<leader>e", function() Snacks.explorer() end, { desc = "Explorer" })
map("n", "<leader><tab>", function() Snacks.explorer() end, { desc = "Explorer" })
map("n", "<leader>0", "<cmd>Trouble symbols toggle focus=false win.position=right<cr>", { desc = "Symbols outline" })
map("n", "<leader>/", "gcc", { remap = true, desc = "Comment line" })
map("x", "<leader>/", "gc", { remap = true, desc = "Comment selection" })
map("n", "<leader>n", function() Snacks.notifier.show_history() end, { desc = "Notifications" })
map("n", "<leader>.", function() Snacks.scratch() end, { desc = "Scratch buffer" })

-- ════════════════════════════════════════════════════════════════════════════
-- <leader>g  Git
-- ════════════════════════════════════════════════════════════════════════════

local gs = function(fn, ...)
  local args = { ... }
  return function() require("gitsigns")[fn](unpack(args)) end
end

map("n", "<leader>gg", function() Snacks.lazygit() end, { desc = "LazyGit" })
map("n", "<leader>gj", gs("nav_hunk", "next"), { desc = "Next hunk" })
map("n", "<leader>gk", gs("nav_hunk", "prev"), { desc = "Prev hunk" })
map("n", "<leader>gl", gs("blame_line"), { desc = "Blame line" })
map("n", "<leader>gL", gs("blame"), { desc = "Blame buffer" })
map("n", "<leader>gp", gs("preview_hunk"), { desc = "Preview hunk" })
map("n", "<leader>gr", gs("reset_hunk"), { desc = "Reset hunk" })
map("n", "<leader>gR", gs("reset_buffer"), { desc = "Reset buffer" })
map("n", "<leader>gs", gs("stage_hunk"), { desc = "Stage / unstage hunk" })
map("n", "<leader>gS", gs("stage_buffer"), { desc = "Stage buffer" })
map("n", "<leader>gd", "<cmd>Gitsigns diffthis HEAD<cr>", { desc = "Diff (buffer vs HEAD)" })
map("n", "<leader>gD", "<cmd>DiffviewOpen<cr>", { desc = "Diffview" })
map("n", "<leader>gb", function() Snacks.picker.git_branches() end, { desc = "Checkout branch" })
map("n", "<leader>gc", function() Snacks.picker.git_log() end, { desc = "Commits" })
map("n", "<leader>gC", function() Snacks.picker.git_log_file() end, { desc = "Commits (current file)" })
map("n", "<leader>gU", function() Snacks.picker.undo() end, { desc = "Undo tree" })
map("n", "<leader>gF", function() Snacks.picker.grep({ search = "^(<<<<<<<|>>>>>>>) ", regex = true }) end,
  { desc = "Merge conflicts" })
map("n", "<leader>gi", utils.interactive_rebase, { desc = "Interactive rebase on default branch" })
map({ "n", "v" }, "<leader>go", function() Snacks.gitbrowse() end, { desc = "Open in browser" })
map("n", "<leader>ga", "<cmd>Pipeline<cr>", { desc = "GitHub Actions" })
map("n", "<leader>gP", function() Snacks.picker.gh_pr() end, { desc = "Pull requests" })
map("n", "<leader>gI", function() Snacks.picker.gh_issue() end, { desc = "Issues" })

-- ════════════════════════════════════════════════════════════════════════════
-- <leader>l  LSP / diagnostics
-- ════════════════════════════════════════════════════════════════════════════

map({ "n", "v" }, "<leader>la", vim.lsp.buf.code_action, { desc = "Code action" })
map("n", "<leader>ls", vim.lsp.buf.signature_help, { desc = "Signature help" })
map("n", "<leader>lr", vim.lsp.buf.rename, { desc = "Rename symbol" })
map({ "n", "v" }, "<leader>lf", function() require("conform").format({ async = true }) end, { desc = "Format" })
map("n", "<leader>li", function() Snacks.picker.lsp_implementations() end, { desc = "Implementations" })
map("n", "<leader>ld", vim.diagnostic.open_float, { desc = "Line diagnostics" })
map("n", "<leader>ll", "<cmd>Trouble diagnostics toggle filter.buf=0<cr>", { desc = "Document diagnostics (Trouble)" })
map("n", "<leader>lL", "<cmd>Trouble diagnostics toggle<cr>", { desc = "Workspace diagnostics (Trouble)" })
map("n", "<leader>lw", function() Snacks.picker.diagnostics() end, { desc = "Diagnostics (picker)" })
map("n", "<leader>lc", utils.copy_file_path, { desc = "Copy file path / URL" })
map("n", "<leader>lC", utils.copy_file_path_and_line, { desc = "Copy file path / URL with line" })
map("n", "<leader>lh", function() vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled()) end,
  { desc = "Toggle inlay hints" })
map("n", "<leader>lI", "<cmd>checkhealth vim.lsp<cr>", { desc = "LSP info" })
map("n", "<leader>lR", "<cmd>lsp restart<cr>", { desc = "LSP restart" })

-- ════════════════════════════════════════════════════════════════════════════
-- <leader>s  Search
-- ════════════════════════════════════════════════════════════════════════════

map("n", "<leader>sf", function() Snacks.picker.files() end, { desc = "Find file (cwd)" })
map("n", "<leader>so", function() Snacks.picker.recent() end, { desc = "Recent files" })
map("n", "<leader>se", function() Snacks.picker.smart() end, { desc = "Smart / frecency" })
map("n", "<leader>sb", function() Snacks.picker.buffers() end, { desc = "Buffers" })
map("n", "<leader>st", function() Snacks.picker.grep() end, { desc = "Live grep" })
map({ "n", "x" }, "<leader>sT", function() Snacks.picker.grep_word() end, { desc = "Grep word / selection" })
map("n", "<leader>ss", function() Snacks.picker.lines() end, { desc = "Search buffer lines" })
map("n", "<leader>sh", function() Snacks.picker.help() end, { desc = "Help" })
map("n", "<leader>sH", function() Snacks.picker.highlights() end, { desc = "Highlight groups" })
map("n", "<leader>sM", function() Snacks.picker.man() end, { desc = "Man pages" })
map("n", "<leader>sR", function() Snacks.picker.registers() end, { desc = "Registers" })
map("n", "<leader>sk", function() Snacks.picker.keymaps() end, { desc = "Keymaps" })
map("n", "<leader>sC", function() Snacks.picker.commands() end, { desc = "Commands" })
map("n", "<leader>sl", function() Snacks.picker.resume() end, { desc = "Resume last search" })
map("n", "<leader>sc", function() Snacks.picker.git_diff({ base = utils.default_branch() }) end,
  { desc = "Changed files (vs default branch)" })
map("n", "<leader>sB", function() Snacks.picker.git_branches() end, { desc = "Git branches" })
map("n", "<leader>sm", function() Snacks.picker.git_status() end, { desc = "Git status" })
map("n", "<leader>sS", function() Snacks.picker.git_stash() end, { desc = "Git stash" })
map("n", "<leader>sn", function() Snacks.picker.files({ cwd = vim.fn.stdpath("config") }) end,
  { desc = "Neovim config files" })

-- ════════════════════════════════════════════════════════════════════════════
-- <leader>u  UI toggles  (Snacks toggles are registered in plugins/snacks.lua)
-- ════════════════════════════════════════════════════════════════════════════

map("n", "<leader>uv", utils.toggle_color_column, { desc = "Toggle color column" })
map("n", "<leader>uc", utils.toggle_cursor_line, { desc = "Toggle cursor line" })
map("n", "<leader>uC", function() Snacks.picker.colorschemes() end, { desc = "Colorschemes" })
map("n", "<leader>uz", function() Snacks.zen() end, { desc = "Zen mode" })
map("n", "<leader>uZ", function() Snacks.zen.zoom() end, { desc = "Zoom window" })
map("n", "<leader>um", "<cmd>RenderMarkdown toggle<cr>", { desc = "Toggle markdown rendering" })

-- ════════════════════════════════════════════════════════════════════════════
-- <leader>i  Sessions
-- ════════════════════════════════════════════════════════════════════════════

map("n", "<leader>is", function() require("persistence").load() end, { desc = "Load session (cwd)" })
map("n", "<leader>il", function() require("persistence").load({ last = true }) end, { desc = "Load last session" })
map("n", "<leader>iS", function() require("persistence").select() end, { desc = "Select session" })
map("n", "<leader>id", function() require("persistence").stop() end, { desc = "Stop persistence" })

-- ════════════════════════════════════════════════════════════════════════════
-- <leader>r  Replace
-- ════════════════════════════════════════════════════════════════════════════

map("n", "<leader>rr", function() require("grug-far").open() end, { desc = "Replace in project" })
map("n", "<leader>rw", function()
  require("grug-far").open({ prefills = { search = vim.fn.expand("<cword>") } })
end, { desc = "Replace word in project" })
map({ "n", "x" }, "<leader>rf", function() require("find-replace").open() end, { desc = "Replace in buffer" })

-- ════════════════════════════════════════════════════════════════════════════
-- <leader>T  Todo
-- ════════════════════════════════════════════════════════════════════════════

map("n", "<leader>Tt", function() Snacks.picker.todo_comments() end, { desc = "Todo" })
map("n", "<leader>TT", function() Snacks.picker.todo_comments({ keywords = { "TODO", "FIX", "FIXME" } }) end,
  { desc = "Todo/Fix/Fixme" })
map("n", "<leader>Tx", "<cmd>Trouble todo toggle<cr>", { desc = "Todo (Trouble)" })
map("n", "<leader>TX", "<cmd>Trouble todo toggle filter = {tag = {TODO,FIX,FIXME}}<cr>",
  { desc = "Todo/Fix/Fixme (Trouble)" })
map("n", "<leader>Te", "<cmd>botright vsplit ~/TODO.md | vertical resize 55<cr>", { desc = "Edit ~/TODO.md sidebar" })

-- ════════════════════════════════════════════════════════════════════════════
-- <leader>C  Call hierarchy
-- ════════════════════════════════════════════════════════════════════════════

map("n", "<leader>Ci", function() Snacks.picker.lsp_incoming_calls() end, { desc = "Incoming calls" })
map("n", "<leader>Co", function() Snacks.picker.lsp_outgoing_calls() end, { desc = "Outgoing calls" })
