-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here
for i = 1, 9 do
  vim.keymap.set("n", "<leader>b" .. i, "<cmd>BufferLineGoToBuffer " .. i .. "<cr>", { desc = "Go to buffer " .. i })
end

vim.keymap.set("n", "<leader>fF", function()
  Snacks.picker.files({ cwd = vim.fn.expand("~") })
end, { desc = "Find files (home)" })

for i = 1, 9 do
  vim.keymap.set("n", "<leader>w" .. i, i .. "<C-w>w", { desc = "Go to window " .. i })
end

local errors_only = false
vim.keymap.set("n", "<leader>ue", function()
  errors_only = not errors_only
  vim.diagnostic.config({
    virtual_text = errors_only and { severity = vim.diagnostic.severity.ERROR } or true,
    signs = errors_only and { severity = vim.diagnostic.severity.ERROR } or true,
    underline = errors_only and { severity = vim.diagnostic.severity.ERROR } or true,
  })
  vim.notify(errors_only and "Diagnostics: errors only" or "Diagnostics: all")
end, { desc = "Toggle errors-only diagnostics" })

-- Diagnostic display mode: how diagnostic messages are shown.
-- Squiggles and signs always remain visible — this only controls the text message.
--   "inline"  = virtual text at end of line (default)
--   "hover"   = float appears when cursor rests on the line
--   "manual"  = only shown via <leader>cd
local DIAG_MODES = { "inline", "hover", "manual" }
local diag_mode_index = 1

local function apply_diag_mode(mode)
  if mode == "inline" then
    vim.diagnostic.config({ virtual_text = true })
    pcall(vim.api.nvim_del_augroup_by_name, "diag_hover_float")
  elseif mode == "hover" then
    vim.diagnostic.config({ virtual_text = false })
    local group = vim.api.nvim_create_augroup("diag_hover_float", { clear = true })
    vim.api.nvim_create_autocmd("CursorHold", {
      group = group,
      callback = function()
        vim.diagnostic.open_float(nil, { focusable = false })
      end,
    })
  elseif mode == "manual" then
    vim.diagnostic.config({ virtual_text = false })
    pcall(vim.api.nvim_del_augroup_by_name, "diag_hover_float")
  end
  vim.notify("Diagnostic display: " .. mode)
end

vim.keymap.set("n", "<leader>ut", function()
  diag_mode_index = diag_mode_index % #DIAG_MODES + 1
  apply_diag_mode(DIAG_MODES[diag_mode_index])
end, { desc = "Cycle diagnostic display (inline/hover/manual)" })

-- Show line diagnostics in a float (works in any mode, required for "manual" mode)
vim.keymap.set("n", "<leader>cd", function()
  vim.diagnostic.open_float(nil, { focusable = true })
end, { desc = "Line diagnostics" })

-- have <leader> fp copy file path to clipboard
vim.keymap.set("n", "<leader>fP", function()
  local path = vim.fn.expand("%:p")
  vim.fn.setreg("+", path)
end, { desc = "Copy file path" })

vim.keymap.set("n", "<leader>fl", function()
  local path = vim.fn.expand("%:.")
  local line = vim.fn.line(".")
  vim.fn.setreg("+", path .. ":" .. line)
end, { desc = "Copy relative path:line" })

vim.keymap.set("n", "<leader>fL", function()
  local path = vim.fn.expand("%:p")
  local line = vim.fn.line(".")
  vim.fn.setreg("+", path .. ":" .. line)
end, { desc = "Copy absolute path:line" })

vim.keymap.set("n", "gF", function()
  local file = vim.fn.expand("<cfile>")
  if file == "" or vim.fn.filereadable(file) == 0 then
    vim.notify("Not a valid file: " .. file, vim.log.levels.WARN)
    return
  end
  vim.cmd("vsplit")
  vim.cmd("edit " .. vim.fn.fnameescape(file))
end, { desc = "Go to file under cursor in vsplit" })

if os.getenv("TMUX") then
  vim.keymap.set('t', '<S-CR>', '\x1b[13;2u', { noremap = true })
end

require("herdr_agent").setup()
