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

