return {
  -- Add Crashdummyy's community registry so Mason can install the Roslyn server.
  -- The official Mason registry doesn't include Roslyn yet.
  {
    "mason-org/mason.nvim",
    opts = {
      registries = {
        "github:mason-org/mason-registry",
        "github:Crashdummyy/mason-registry",
      },
    },
  },

  -- The LazyVim dotnet extra enables OmniSharp by default — disable it
  -- since we're using Roslyn instead (same engine that powers VS Code's C# extension).
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        omnisharp = { enabled = false },
      },
    },
  },

  -- Roslyn LSP — the modern C# language server (replaces OmniSharp).
  -- Server-side settings live in after/lsp/roslyn.lua (Neovim 0.11 convention).
  {
    "seblyng/roslyn.nvim",
    ft = "cs",
    ---@module 'roslyn.config'
    ---@type RoslynNvimConfig
    opts = {
      -- Delegate file watching to the Roslyn server instead of Neovim's watcher.
      -- Avoids macOS EMFILE (too many open files) errors on larger solutions.
      filewatching = "roslyn",

      -- Only pick .sln files within the directory Neovim opened — ignore
      -- solutions found in parent directories (matches VS Code behavior).
      ignore_target = function(target)
        return not vim.startswith(target, vim.fn.getcwd())
      end,
    },
    config = function(_, opts)
      -- Auto-run dotnet restore before Roslyn starts (like VS Code does).
      local sln = vim.fn.glob(vim.fn.getcwd() .. "/*.sln")
      if sln ~= "" then
        vim.fn.jobstart({ "dotnet", "restore" }, {
          cwd = vim.fn.getcwd(),
          on_exit = function(_, code)
            if code ~= 0 then
              vim.notify("dotnet restore failed (exit " .. code .. ")", vim.log.levels.WARN)
            end
          end,
        })
      end
      require("roslyn").setup(opts)
    end,
  },

  -- nvim-dap removed its setup() function, but the LazyVim dotnet extra defines
  -- opts for it — which makes lazy.nvim try to call dap.setup(). Providing a
  -- config function stops that. The dotnet extra's opts function already applies
  -- adapters/configurations as side effects, so we just need to let it run.
  {
    "mfussenegger/nvim-dap",
    optional = true,
    config = function(_, opts)
      if type(opts) == "function" then
        opts()
      end
    end,
  },
}
