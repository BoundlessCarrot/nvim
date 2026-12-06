-- find-replace.nvim: tiny floating find & replace for the current buffer.
--
-- Matching is literal (no regex). Case sensitivity and scope (whole file vs.
-- selected lines) can be toggled from inside the popup.
--
-- Keys inside the popup:
--   <CR>          replace all matches (in scope) and close
--   <S-CR>        replace the current match and jump to the next one
--   <C-n>/<Down>  next match          <C-p>/<Up>  previous match
--   <Tab>         switch between Find and Replace
--   <M-c>         toggle case sensitivity
--   <M-s>         toggle scope: whole file <-> selected lines
--   <Esc>/q (normal mode), <C-c>   cancel (restores cursor position)

local M = {}

M.config = {
  ignore_case = false, -- default case mode when the popup opens
}

local ns = vim.api.nvim_create_namespace("find_replace")

local CUR_HL = vim.fn.hlexists("CurSearch") == 1 and "CurSearch" or "IncSearch"

-- All literal matches of `find` in `buf`, as { row, col, end_col } (0-based,
-- end-exclusive), optionally limited to a { first_row, last_row } range.
local function find_matches(buf, find, ignore_case, range)
  local matches = {}
  if find == "" then return matches end
  local first, last = 0, -1
  if range then first, last = range[1], range[2] + 1 end
  -- string.lower only changes ASCII, so byte offsets stay identical.
  local needle = ignore_case and find:lower() or find
  for i, line in ipairs(vim.api.nvim_buf_get_lines(buf, first, last, false)) do
    local hay = ignore_case and line:lower() or line
    local start = 1
    while true do
      local s, e = hay:find(needle, start, true)
      if not s then break end
      matches[#matches + 1] = { row = first + i - 1, col = s - 1, end_col = e }
      start = e + 1
    end
  end
  return matches
end

-- Index of the first match at or after (row, col), wrapping to 1.
local function index_from(matches, row, col)
  for i, m in ipairs(matches) do
    if m.row > row or (m.row == row and m.col >= col) then return i end
  end
  return #matches > 0 and 1 or 0
end

-- Inspect the current mode to work out the default Find text and selection.
-- Returns find_text, selection_range (or nil), start_in_selection.
local function initial_state()
  local mode = vim.fn.mode()
  if mode == "v" or mode == "V" or mode == "\22" then
    local text = vim.fn.getregion(vim.fn.getpos("v"), vim.fn.getpos("."), { type = mode })
    vim.api.nvim_feedkeys(vim.keycode("<Esc>"), "nx", false)
    local range = { vim.fn.line("'<") - 1, vim.fn.line("'>") - 1 }
    -- A selection inside one line is a search term; a multi-line one is a scope.
    if mode == "v" and #text == 1 then return text[1], range, false end
    return "", range, true
  end
  local s, e = vim.fn.line("'<"), vim.fn.line("'>")
  local range = (s > 0 and e > 0) and { s - 1, e - 1 } or nil
  return vim.fn.expand("<cword>"), range, false
end

function M.open()
  local target = vim.api.nvim_get_current_buf()
  local target_win = vim.api.nvim_get_current_win()
  if not vim.bo[target].modifiable then
    vim.notify("Buffer is not modifiable", vim.log.levels.WARN)
    return
  end

  local find_text, sel_range, use_sel = initial_state()
  local view = vim.fn.winsaveview()

  local state = {
    ignore_case = M.config.ignore_case,
    use_sel = use_sel,
    matches = {},
    current = 0,
    anchor = { view.lnum - 1, view.col }, -- where "next match" is measured from
  }

  local width = math.min(64, math.floor(vim.o.columns * 0.7))
  local row = math.floor((vim.o.lines - 6) / 2)
  local col = math.floor((vim.o.columns - width) / 2)

  local function make_input(title, r, text)
    local b = vim.api.nvim_create_buf(false, true)
    vim.bo[b].bufhidden = "wipe"
    vim.api.nvim_buf_set_lines(b, 0, -1, false, { text })
    local w = vim.api.nvim_open_win(b, false, {
      relative = "editor",
      row = r,
      col = col,
      width = width,
      height = 1,
      style = "minimal",
      border = "rounded",
      title = " " .. title .. " ",
      title_pos = "left",
    })
    return b, w
  end

  local find_buf, find_win = make_input("Find", row, find_text)
  local repl_buf, repl_win = make_input("Replace with", row + 3, "")
  vim.api.nvim_win_set_config(repl_win, {
    footer = " ⏎ all · ⇧⏎ one · ^n/^p next/prev · M-c case · M-s scope ",
    footer_pos = "center",
  })

  local function get(b) return vim.api.nvim_buf_get_lines(b, 0, 1, false)[1] or "" end
  local function range() return state.use_sel and sel_range or nil end

  local closed = false
  local function close(restore)
    if closed then return end
    closed = true
    vim.cmd("stopinsert")
    vim.api.nvim_buf_clear_namespace(target, ns, 0, -1)
    for _, w in ipairs({ find_win, repl_win }) do
      if vim.api.nvim_win_is_valid(w) then vim.api.nvim_win_close(w, true) end
    end
    if vim.api.nvim_win_is_valid(target_win) then
      vim.api.nvim_set_current_win(target_win)
      if restore then vim.fn.winrestview(view) end
    end
  end

  -- Redraw highlights, the status footer, and move the cursor to the current match.
  local function render()
    vim.api.nvim_buf_clear_namespace(target, ns, 0, -1)
    for i, m in ipairs(state.matches) do
      vim.api.nvim_buf_set_extmark(target, ns, m.row, m.col, {
        end_col = m.end_col,
        hl_group = i == state.current and CUR_HL or "Search",
        priority = i == state.current and 200 or 100,
      })
    end
    if sel_range and state.use_sel then
      -- Dim marker in the sign column so the scope is visible.
      for r = sel_range[1], sel_range[2] do
        vim.api.nvim_buf_set_extmark(target, ns, r, 0, { sign_text = "┃", sign_hl_group = "Comment" })
      end
    end

    local m = state.matches[state.current]
    if m and vim.api.nvim_win_is_valid(target_win) then
      vim.api.nvim_win_set_cursor(target_win, { m.row + 1, m.col })
      vim.api.nvim_win_call(target_win, function() vim.cmd("normal! zv") end)
    end

    local count = #state.matches == 0 and "no matches"
      or ("%d/%d"):format(state.current, #state.matches)
    local status = (" %s · %s · %s "):format(
      count,
      state.ignore_case and "ignore case" or "match case",
      state.use_sel and "selection" or "file"
    )
    if vim.api.nvim_win_is_valid(find_win) then
      vim.api.nvim_win_set_config(find_win, { footer = status, footer_pos = "right" })
    end
  end

  local function refresh()
    state.matches = find_matches(target, get(find_buf), state.ignore_case, range())
    state.current = index_from(state.matches, state.anchor[1], state.anchor[2])
    render()
  end

  local function step(delta)
    local n = #state.matches
    if n == 0 then return end
    state.current = (state.current - 1 + delta) % n + 1
    local m = state.matches[state.current]
    state.anchor = { m.row, m.col }
    render()
  end

  local function replace_all()
    local repl = get(repl_buf)
    local matches = state.matches
    close(false)
    -- Back to front so earlier positions stay valid. One callback = one undo step.
    for i = #matches, 1, -1 do
      local m = matches[i]
      vim.api.nvim_buf_set_text(target, m.row, m.col, m.row, m.end_col, { repl })
    end
    local n = #matches
    vim.notify(("Replaced %d occurrence%s"):format(n, n == 1 and "" or "s"))
  end

  local function replace_one()
    local m = state.matches[state.current]
    if not m then return end
    local repl = get(repl_buf)
    vim.api.nvim_buf_set_text(target, m.row, m.col, m.row, m.end_col, { repl })
    -- Continue searching after the inserted text so it isn't re-matched.
    state.anchor = { m.row, m.col + #repl }
    refresh()
  end

  local function toggle_case()
    state.ignore_case = not state.ignore_case
    refresh()
  end

  local function toggle_scope()
    if not sel_range then
      vim.notify("No selection to limit to (select lines in visual mode first)", vim.log.levels.WARN)
      return
    end
    state.use_sel = not state.use_sel
    refresh()
  end

  local function focus(w)
    vim.api.nvim_set_current_win(w)
    vim.cmd("startinsert!")
  end

  for _, pair in ipairs({ { find_buf, repl_win }, { repl_buf, find_win } }) do
    local b, other = pair[1], pair[2]
    local function map(modes, lhs, fn) vim.keymap.set(modes, lhs, fn, { buffer = b, nowait = true }) end
    map({ "i", "n" }, "<CR>", replace_all)
    map({ "i", "n" }, "<S-CR>", replace_one)
    map({ "i", "n" }, "<C-n>", function() step(1) end)
    map({ "i", "n" }, "<Down>", function() step(1) end)
    map({ "i", "n" }, "<C-p>", function() step(-1) end)
    map({ "i", "n" }, "<Up>", function() step(-1) end)
    map("n", "n", function() step(1) end)
    map("n", "N", function() step(-1) end)
    map({ "i", "n" }, "<M-c>", toggle_case)
    map({ "i", "n" }, "<M-s>", toggle_scope)
    map({ "i", "n" }, "<Tab>", function() focus(other) end)
    map({ "i", "n" }, "<S-Tab>", function() focus(other) end)
    map("n", "<Esc>", function() close(true) end)
    map("n", "q", function() close(true) end)
    map("i", "<C-c>", function() close(true) end)
    -- Close everything if the user leaves the popup some other way.
    vim.api.nvim_create_autocmd("WinLeave", {
      buffer = b,
      callback = function()
        vim.schedule(function()
          local cur = vim.api.nvim_get_current_win()
          if cur ~= find_win and cur ~= repl_win then close(false) end
        end)
      end,
    })
  end

  vim.api.nvim_create_autocmd({ "TextChanged", "TextChangedI" }, {
    buffer = find_buf,
    callback = refresh,
  })

  refresh()
  -- Start in Replace if Find was prefilled, otherwise in Find.
  focus(get(find_buf) ~= "" and repl_win or find_win)
end

function M.setup(opts)
  M.config = vim.tbl_deep_extend("force", M.config, opts or {})
  vim.api.nvim_create_user_command("FindReplace", M.open, { desc = "Find & replace in buffer" })
end

return M
