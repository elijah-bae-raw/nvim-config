return {
  {
    "nvim-telescope/telescope.nvim",
    opts = {
      pickers = {
        find_files = {
          find_command = { "rg", "--files", "--hidden", "--no-ignore", "--glob", "!.git", "--glob", "!.venv" },
        },
      },
    },
  },
}
