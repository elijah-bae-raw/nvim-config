-- Options are automatically loaded before lazy.nvim startup
-- Default options that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua
-- Add any additional options here
vim.opt.laststatus = 0
vim.diagnostic.config({
  virtual_text = true,
  float = {
    border = "rounded",
  },
})
vim.g.autoformat = false
vim.g.lazyvim_python_lsp = "basedpyright"
vim.g.snacks_animate = false
vim.lsp.inlay_hint.enable(true)
vim.opt.number = true
vim.opt.relativenumber = false


-- Open the editor when loading a session
vim.api.nvim_create_autocmd("User", {
  pattern = "PersistenceLoadPost",
  callback = function()
    Snacks.explorer()
  end,
})

if vim.lsp.inlay_hint then
  vim.lsp.inlay_hint.enable(true)
end

vim.opt.scrollback=-1


