local M = {}

-- Git files when inside a repo, plain file search otherwise
M.git_or_files = function()
  if vim.fs.root(0, ".git") then
    Snacks.picker.git_files({ untracked = true })
  else
    Snacks.picker.files()
  end
end

-- Default branch of origin (falls back to "main")
M.default_branch = function()
  local out = vim.fn.systemlist("git rev-parse --abbrev-ref origin/HEAD 2>/dev/null")[1]
  if vim.v.shell_error ~= 0 or not out or out == "" then
    return "main"
  end
  return (out:gsub("^origin/", ""))
end

M.toggle_color_column = function()
  vim.wo.colorcolumn = vim.wo.colorcolumn == "" and "80" or ""
end

M.toggle_cursor_line = function()
  vim.wo.cursorline = not vim.wo.cursorline
end

M.toggle_go_test = function()
  local current_file = vim.fn.expand("%:p")
  local target
  if current_file:match("_test%.go$") then
    target = current_file:gsub("_test%.go$", ".go")
  elseif current_file:match("%.go$") then
    target = current_file:gsub("%.go$", "_test.go")
  else
    return vim.notify("Not a Go file", vim.log.levels.WARN)
  end
  if vim.fn.filereadable(target) == 1 then
    vim.cmd.edit(target)
  else
    vim.notify("No corresponding file: " .. vim.fn.fnamemodify(target, ":t"), vim.log.levels.WARN)
  end
end

-- GitHub URL for the current file (optionally with line), or the absolute path outside git
local function file_url(with_line)
  local file = vim.fn.expand("%:p")
  local line = with_line and ("#L" .. vim.fn.line(".")) or ""
  local root = vim.fs.root(0, ".git")
  local remote = root and vim.fn.systemlist("git remote get-url origin 2>/dev/null")[1]
  if not root or vim.v.shell_error ~= 0 or not remote then
    return file .. line
  end
  remote = remote:gsub("^git@github.com:", "https://github.com/"):gsub("%.git$", "")
  local branch = vim.fn.systemlist("git rev-parse --abbrev-ref HEAD")[1]
  return ("%s/blob/%s/%s%s"):format(remote, branch, file:sub(#root + 2), line)
end

M.copy_file_path = function()
  local url = file_url(false)
  vim.fn.setreg("+", url)
  vim.notify("Copied: " .. url)
end

M.copy_file_path_and_line = function()
  local url = file_url(true)
  vim.fn.setreg("+", url)
  vim.notify("Copied: " .. url)
end

-- Interactive rebase onto the (freshly fetched) default branch via fugitive
M.interactive_rebase = function()
  local base = M.default_branch()
  vim.fn.system({ "git", "fetch", "origin", base .. ":" .. base })
  vim.cmd("Git rebase -i " .. base)
end

return M
