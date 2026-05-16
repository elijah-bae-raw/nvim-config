return {
  {
    "neovim/nvim-lspconfig",
    opts = {
      inlay_hints = {
        enabled = true,
      },
      servers = {
        basedpyright = {
          settings = {
            basedpyright = {
              openFilesOnly = false,
              analysis = {
                typeCheckingMode = "standard",
                diagnosticMode = "workspace",
                inlayHints = {
                  functionReturnTypes = true,
                  variableTypes = true,
                  callArgumentNames = true,
                  pytestParameters = true,
                },
              },
            },
          },
        },
        ruff = {
          init_options = {
            settings = {
              lineLength = 80,
            },
          },
        },
      },
    },
  },
}
