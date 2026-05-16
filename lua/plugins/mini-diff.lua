return {
  "nvim-mini/mini.diff",
  keys = {
    {
      "<leader>dm",
      function()
        local path = vim.api.nvim_buf_get_name(0)
        local rel_path = vim.fn.systemlist("git ls-files --full-name " .. vim.fn.shellescape(path))[1]
        if not rel_path or rel_path == "" then
          vim.notify("Not a git-tracked file", vim.log.levels.WARN)
          return
        end
        local ref_text = vim.fn.system("git show main:" .. vim.fn.shellescape(rel_path))
        if vim.v.shell_error ~= 0 then
          vim.notify("Could not get file from main", vim.log.levels.ERROR)
          return
        end
        MiniDiff.set_ref_text(0, ref_text)
      end,
      desc = "Diff against main",
    },
    {
      "<leader>dh",
      function()
        MiniDiff.disable(0)
        MiniDiff.enable(0)
      end,
      desc = "Diff reset to HEAD",
    },
  },
}
