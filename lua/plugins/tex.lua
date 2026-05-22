return {
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        texlab = {
          settings = {
            texlab = {
              formatterLineLength = 80,
            },
          },
        },
      },
    },
  },
}
