return {
  "harrisoncramer/gitlab.nvim",
  dependencies = {
    "MunifTanjim/nui.nvim",
    "nvim-lua/plenary.nvim",
    "sindrets/diffview.nvim",
  },
  build = function()
    require("gitlab.server").build(true)
  end,
  config = function()
    require("gitlab").setup({
      auth_provider = function()
        return os.getenv("GITLAB_API_TOKEN"), os.getenv("GITLAB_URL"), nil
      end,
    })
  end,
}
