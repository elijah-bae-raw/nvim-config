return {
  {
    "nvim-lualine/lualine.nvim",
    init = function()
      vim.g.lualine_laststatus = 0
    end,
    opts = function(_, opts)
      opts.options = opts.options or {}
      opts.options.globalstatus = false
      opts.sections = {}
      opts.inactive_sections = {}
      opts.winbar = {
        lualine_a = { "mode" },
        lualine_b = { "branch" },
        lualine_c = { { "filename", path = 1 } },
        lualine_x = { "diagnostics" },
        lualine_y = { "filetype" },
        lualine_z = { "location" },
      }
      opts.inactive_winbar = {
        lualine_c = { { "filename", path = 1 } },
        lualine_x = { "diagnostics" },
        lualine_y = { "filetype" },
      }
    end,
  },
}
