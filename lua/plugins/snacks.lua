-- Snacks: dashboard, pickers, explorer, lazygit, terminal, notifications, toggles.
-- Keymaps that call Snacks live in lua/core/keymaps.lua.

-- Pick a random logo that fits the window, padded so every row has the same
-- width. Snacks centers each header row on its own, so ragged rows (or a first
-- row missing its leading spaces) would shift relative to each other.
local function random_logo()
  local fits = {}
  for _, logo in ipairs(require("core.logos")) do
    local lines = vim.split(logo, "\n", { plain = true })
    local width = 0
    for _, l in ipairs(lines) do
      width = math.max(width, vim.fn.strdisplaywidth(l))
    end
    if width <= vim.o.columns - 4 and #lines <= vim.o.lines - 18 then
      table.insert(fits, { lines = lines, width = width })
    end
  end
  if #fits == 0 then
    return "N E O V I M"
  end
  math.randomseed(vim.uv.hrtime() % 2 ^ 31)
  local pick = fits[math.random(#fits)]
  for i, l in ipairs(pick.lines) do
    pick.lines[i] = l .. string.rep(" ", pick.width - vim.fn.strdisplaywidth(l))
  end
  return table.concat(pick.lines, "\n")
end

return {
  "folke/snacks.nvim",
  priority = 1000,
  lazy = false,
  ---@type snacks.Config
  opts = {
    bigfile = { enabled = true },
    dashboard = {
      enabled = true,
      preset = {
        header = random_logo(),
        keys = {
          { icon = " ", key = "f", desc = "Find file", action = ":lua require('core.utils').git_or_files()" },
          { icon = " ", key = "n", desc = "New file", action = ":ene | startinsert" },
          { icon = " ", key = "r", desc = "Recent files", action = ":lua Snacks.picker.recent()" },
          { icon = " ", key = "c", desc = "Changed files", action = ":lua Snacks.picker.git_status()" },
          { icon = " ", key = "g", desc = "Find text", action = ":lua Snacks.picker.grep()" },
          { icon = " ", key = "s", desc = "Restore session", section = "session" },
          { icon = " ", key = "C", desc = "Config", action = ":lua Snacks.picker.files({ cwd = vim.fn.stdpath('config') })" },
          { icon = "󰒲 ", key = "l", desc = "Lazy", action = ":Lazy" },
          { icon = " ", key = "q", desc = "Quit", action = ":qa" },
        },
      },
      sections = {
        { section = "header" },
        { section = "keys", gap = 1, padding = 1 },
        { section = "startup" },
      },
    },
    explorer = { enabled = true },
    image = { enabled = true },
    input = { enabled = true },
    notifier = { enabled = true, timeout = 3000 },
    picker = {
      enabled = true,
      sources = {
        files = { hidden = true },
      },
    },
    quickfile = { enabled = true },
    scope = { enabled = true },
    statuscolumn = { enabled = true },
    words = { enabled = true },
    terminal = {
      win = { position = "float", width = 0.8, height = 0.8 },
    },
  },
  init = function()
    vim.api.nvim_create_autocmd("User", {
      pattern = "VeryLazy",
      callback = function()
        -- <leader>u toggles
        Snacks.toggle.option("spell", { name = "Spelling" }):map("<leader>us")
        Snacks.toggle.option("wrap", { name = "Wrap" }):map("<leader>uw")
        Snacks.toggle.option("relativenumber", { name = "Relative number" }):map("<leader>ur")
        Snacks.toggle.line_number():map("<leader>un")
        Snacks.toggle.diagnostics():map("<leader>ud")
        Snacks.toggle.inlay_hints():map("<leader>uh")
        Snacks.toggle.treesitter():map("<leader>uT")
        Snacks.toggle.indent():map("<leader>ui")
        Snacks.toggle
          .option("background", { off = "light", on = "dark", name = "Dark background" })
          :map("<leader>ub")
      end,
    })
  end,
}
