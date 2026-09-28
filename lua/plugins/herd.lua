return {
  "MomePP/herd.nvim",
  event = "VeryLazy",
  opts = {
    -- mode = "native",
    -- placement = "workspace",  -- optional, see below
    tools = {
      claude = { cmd = { "claude" } },
      codex  = { cmd = { "codex" } },
    },
  },
}
