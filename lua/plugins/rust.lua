return {
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        rust_analyzer = {
          settings = {
            ["rust-analyzer"] = {
              diagnostics = { enable = true },
              check = { command = "check" },
              files = { watcher = "server" },
            },
          },
        },
      },
    },
  },
}

