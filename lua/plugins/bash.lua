return {
  -- Treesitter parser for syntax highlighting
  {
    "nvim-treesitter/nvim-treesitter",
    opts = { ensure_installed = { "bash" } },
  },

  -- LSP: bash-language-server
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        bashls = {},
      },
    },
  },

  -- Linting & formatting tools via Mason
  {
    "mason-org/mason.nvim",
    opts = { ensure_installed = { "shellcheck", "shfmt" } },
  },
}
