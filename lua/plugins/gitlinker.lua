return {
  "linrongbin16/gitlinker.nvim",
  cmd = "GitLink",
  opts = function()
    return {
      router = {
        browse = {
          ["^cloudlab%.epic%.com"] = require("gitlinker.routers").gitlab_browse,
        },
        blame = {
          ["^cloudlab%.epic%.com"] = require("gitlinker.routers").gitlab_blame,
        },
      },
    }
  end,
  keys = {
    { "<leader>gr", "<cmd>GitLink<cr>", mode = { "n", "v" }, desc = "Copy git permalink to clipboard" },
    { "<leader>gR", "<cmd>GitLink!<cr>", mode = { "n", "v" }, desc = "Open git permalink in browser" },
  },
}
