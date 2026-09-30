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

      local dap = require("dap")
      dap.adapters.netcoredbg = {
        type = "executable",
        command = "/Users/ebaraw/Desktop/repos/third-party/netcoredbg/bin/netcoredbg",
        args = { "--interpreter=vscode" },
        options = {
          detached = false,
        },
      }

      local function pick_dotnet_process()
        return require("dap.utils").pick_process({
          prompt = "Select .NET process: ",
          filter = function(process)
            local name = process.name:lower()
            return name:find("epic.cloud.cognitive.aiservices", 1, true)
              or name:find("dotnet", 1, true)
          end,
        })
      end

      -- launch.json uses VS Code's adapter name; NetCoreDbg implements the
      -- same CoreCLR DAP contract for Neovim. VS Code's C# extension normally
      -- supplies processId for attach configurations, so do that here.
      dap.adapters.coreclr = function(resolve, config)
        config.justMyCode = false
        config.enableStepFiltering = false

        if config.request == "attach" and not config.processId then
          local process_id = pick_dotnet_process()
          if process_id == dap.ABORT then
            return
          end
          config.processId = process_id
        end
        resolve(dap.adapters.netcoredbg)
      end

      table.insert(dap.configurations.cs, {
        type = "netcoredbg",
        name = "Attach to .NET process",
        request = "attach",
        processId = pick_dotnet_process,
      })
    end,
  },
}
