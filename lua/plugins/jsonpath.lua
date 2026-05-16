return {
  "phelipetls/jsonpath.nvim",
  ft = { "json", "jsonc" },
  keys = {
    {
      "<leader>jy",
      function()
        vim.fn.setreg("+", require("jsonpath").get())
      end,
      ft = { "json", "jsonc" },
      desc = "Yank JSON path (jq)",
    },
  },
}
