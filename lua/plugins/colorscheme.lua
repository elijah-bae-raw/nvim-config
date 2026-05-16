return {
  -- add the vscode colorscheme
  { "Mofiqul/vscode.nvim" },

  -- configure LazyVim to load it
  {
    "LazyVim/LazyVim",
    opts = {
      colorscheme = "vscode",
    },
  },
}
