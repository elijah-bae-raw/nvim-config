-- Autocmds are automatically loaded on the VeryLazy event
-- Default autocmds that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/autocmds.lua
--
-- Add any additional autocmds here
-- with `vim.api.nvim_create_autocmd`
--
-- Or remove existing autocmds by their group name (which is prefixed with `lazyvim_` for the defaults)
-- e.g. vim.api.nvim_del_augroup_by_name("lazyvim_wrap_spell")

---@diagnostic disable: undefined-global

-- Show spell error suggestions when cursor holds on a misspelled word
vim.api.nvim_create_autocmd("CursorHold", {
  group = vim.api.nvim_create_augroup("spell_float", { clear = true }),
  callback = function()
    if not vim.wo.spell then
      return
    end
    local word = vim.fn.expand("<cword>")
    local bad = vim.fn.spellbadword(word)
    if bad[1] == "" then
      return
    end

    local suggestions = vim.fn.spellsuggest(bad[1], 5)
    local lines = { bad[1] .. " — " .. bad[2] }
    if #suggestions > 0 then
      table.insert(lines, "Suggestions: " .. table.concat(suggestions, ", "))
    end
    vim.lsp.util.open_floating_preview(lines, "", { focusable = false, border = "rounded" })
  end,
})

vim.api.nvim_create_user_command("DiffMR", function()
  vim.cmd("DiffviewOpen origin/main...HEAD")
end, {})

vim.api.nvim_create_user_command("DiffMRAndUnstaged", function()
  local merge_base = vim.fn.system("git merge-base origin/main HEAD"):gsub("%s+", "")
  vim.cmd("DiffviewOpen " .. merge_base)
end, {})

vim.api.nvim_create_user_command("ConfigReload", function()
  local config_dir = vim.fn.stdpath("config") .. "/lua/config"
  for name, _ in pairs(package.loaded) do
    if name:match("^config%.") then
      package.loaded[name] = nil
    end
  end
  dofile(config_dir .. "/options.lua")
  dofile(config_dir .. "/autocmds.lua")
  dofile(config_dir .. "/keymaps.lua")
  vim.notify("Config reloaded", vim.log.levels.INFO)
end, {})

local function set_python_path(path)
  local clients = vim.lsp.get_clients({ name = "basedpyright" })
  if #clients == 0 then
    vim.notify("basedpyright not running", vim.log.levels.WARN)
    return
  end
  for _, client in ipairs(clients) do
    client.settings = vim.tbl_deep_extend("force", client.settings or {}, {
      python = { pythonPath = path },
    })
    client.notify("workspace/didChangeConfiguration", { settings = client.settings })
  end
  vim.notify("basedpyright pythonPath -> " .. path)
end

vim.api.nvim_create_user_command("PyPath", function(opts)
  set_python_path(opts.args)
end, { nargs = 1, complete = "file" })

vim.api.nvim_create_user_command("PySelect", function()
  local candidates = vim.fn.systemlist("fd -HI -t f 'python$' .venv venv 2>/dev/null")
  if vim.v.shell_error ~= 0 or #candidates == 0 then
    vim.notify("no interpreters found under .venv/venv", vim.log.levels.WARN)
    return
  end
  vim.ui.select(candidates, { prompt = "Python interpreter" }, function(choice)
    if choice then
      set_python_path(vim.fn.fnamemodify(choice, ":p"))
    end
  end)
end, {})
