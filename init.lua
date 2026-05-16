-- bootstrap lazy.nvim, LazyVim and your plugins
require("config.lazy")
local function get_title()
  local cwd = vim.fn.getcwd()
  local home = vim.env.HOME or ""

  -- Check if we're in a git repo
  local git_common_dir =
    vim.fn.system("git -C " .. vim.fn.shellescape(cwd) .. " rev-parse --git-common-dir 2>/dev/null")
  git_common_dir = git_common_dir:gsub("%s+$", "")

  if vim.v.shell_error == 0 and git_common_dir ~= "" then
    local branch = vim.fn.system("git -C " .. vim.fn.shellescape(cwd) .. " branch --show-current 2>/dev/null")
    branch = branch:gsub("%s+$", "")
    if branch == "" then
      -- Detached HEAD — show short SHA instead
      branch = vim.fn.system("git -C " .. vim.fn.shellescape(cwd) .. " rev-parse --short HEAD 2>/dev/null")
      branch = branch:gsub("%s+$", "")
    end

    -- --git-common-dir returns ".git" (relative) for regular repos, or an absolute path for worktrees
    -- Resolve to absolute, go up one level, then take the directory name
    local abs_git_dir = vim.fn.fnamemodify(git_common_dir, ":p:h")
    local repo_dir = vim.fn.fnamemodify(abs_git_dir, ":h")
    local repo_name = vim.fn.fnamemodify(repo_dir, ":t")

    -- Use --show-toplevel for the subpath (this is the worktree root, not the main repo)
    local toplevel = vim.fn.system("git -C " .. vim.fn.shellescape(cwd) .. " rev-parse --show-toplevel 2>/dev/null")
    toplevel = toplevel:gsub("%s+$", "")

    local label = repo_name .. "@" .. branch
    if cwd ~= toplevel then
      local subpath = cwd:sub(#toplevel + 2) -- +2 to skip the trailing /
      label = label .. "[" .. subpath .. "]"
    end

    return "nvim - " .. label
  end

  -- Fallback: not in a git repo
  local desktop = home .. "/Desktop/"
  if cwd:sub(1, #desktop) == desktop then
    return "nvim - " .. cwd:sub(#desktop + 1)
  elseif cwd == home .. "/Desktop" then
    return "nvim - Desktop"
  elseif cwd:sub(1, #home) == home then
    return "nvim - ~" .. cwd:sub(#home + 1)
  else
    return "nvim - " .. cwd
  end
end

vim.o.title = true
vim.o.titlestring = get_title()
