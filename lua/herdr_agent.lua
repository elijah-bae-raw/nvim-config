-- ~/.config/nvim/lua/herdr_agent.lua
-- Load it from lua/config/keymaps.lua with: require("herdr_agent").setup()
--
-- Spawn claude/codex as herdr-owned agents and show them in regular nvim
-- terminal buffers (via `herdr terminal attach`). herdr owns the PTY, so
-- detection, `herdr agent prompt/wait`, and persistence all keep working;
-- closing the buffer only detaches.
--
--   :HerdrAgent [claude|codex] [name] [split|vsplit|tab]  spawn + open in a buffer
--   :HerdrRename <name>  (or just `:file <name>` in the agent buffer)
--   :HerdrAttach <name> [split|vsplit|tab]          reattach to a running agent
--   :HerdrKill [name]                               close the agent's herdr tab
--   visual <leader>hs                               send selection (no submit)

local M = {}

local AGENTS_WS_LABEL = "agents" -- used when nvim is not running inside herdr

local function notify(msg, level)
  vim.notify("herdr: " .. msg, level or vim.log.levels.INFO)
end

-- Run a herdr CLI command synchronously and return the decoded `result`.
local function herdr(args)
  local res = vim.system(vim.list_extend({ "herdr" }, args), { text = true }):wait()
  local out = res.code == 0 and res.stdout or res.stderr
  local ok, decoded = pcall(vim.json.decode, out)
  if res.code ~= 0 then
    local msg = ok and decoded.error and decoded.error.message or vim.trim(out)
    return nil, msg, ok and decoded.error and decoded.error.code or nil
  end
  if not ok then
    return nil, "unexpected output: " .. out
  end
  return decoded.result
end

local function agents_workspace()
  local list, err = herdr({ "workspace", "list" })
  if not list then
    return nil, err
  end
  for _, ws in ipairs(list.workspaces) do
    if ws.label == AGENTS_WS_LABEL then
      return ws.workspace_id
    end
  end
  local created, cerr = herdr({
    "workspace", "create", "--label", AGENTS_WS_LABEL, "--cwd", vim.fn.getcwd(), "--no-focus",
  })
  if not created then
    return nil, cerr
  end
  return created.workspace.workspace_id
end

-- Create an unfocused tab: in nvim's own workspace when nvim runs inside
-- herdr (sidebar status then belongs to this project), else in "agents".
local function create_tab(label)
  local function try(ws)
    return herdr({
      "tab", "create", "--workspace", ws, "--label", label, "--cwd", vim.fn.getcwd(), "--no-focus",
    })
  end
  local here = vim.env.HERDR_WORKSPACE_ID
  if here and here ~= "" then
    local tab = try(here)
    if tab then
      return tab
    end
  end
  local ws, err = agents_workspace()
  if not ws then
    return nil, err
  end
  return try(ws)
end

-- Open `cmd` as a terminal job in a fresh buffer (current window by default).
local function open_term(cmd, meta, where)
  if where and where ~= "" then
    vim.cmd(where)
  end
  vim.cmd("enew")
  local buf = vim.api.nvim_get_current_buf()
  vim.fn.jobstart(cmd, { term = true })
  pcall(vim.api.nvim_buf_set_name, buf, "herdr://" .. meta.name)
  vim.b[buf].herdr_agent = meta.name
  vim.b[buf].herdr_pane = meta.pane
  vim.b[buf].herdr_tab = meta.tab
  M.last = meta
  vim.cmd("startinsert")
  return buf
end

-- `agent start` needs the pane at a shell prompt; retry while the shell boots.
local function start_agent(name, kind, pane, tries)
  tries = tries or 0
  vim.system({ "herdr", "agent", "start", name, "--kind", kind, "--pane", pane }, { text = true }, function(res)
    vim.schedule(function()
      if res.code == 0 then
        notify(("started %s"):format(name))
        return
      end
      if res.stderr:find("agent_pane_busy", 1, true) and tries < 20 then
        vim.defer_fn(function()
          start_agent(name, kind, pane, tries + 1)
        end, 250)
        return
      end
      notify(("failed to start %s: %s"):format(name, vim.trim(res.stderr)), vim.log.levels.ERROR)
    end)
  end)
end

local function default_name(kind)
  return ("%s-%s"):format(kind, os.date("%H%M%S"))
end

function M.spawn(kind, where, name)
  kind = (kind and kind ~= "") and kind or "claude"
  name = (name and name ~= "") and name or default_name(kind)
  if herdr({ "agent", "get", name }) then
    return notify(("an agent named %s already exists"):format(name), vim.log.levels.ERROR)
  end
  local tab, err = create_tab(name)
  if not tab then
    return notify("could not create tab: " .. tostring(err), vim.log.levels.ERROR)
  end
  local p = tab.root_pane
  -- Attach first so the pane is sized to this window, then start the agent.
  open_term(
    { "herdr", "terminal", "attach", p.terminal_id, "--takeover" },
    { name = name, pane = p.pane_id, tab = p.tab_id },
    where
  )
  start_agent(name, kind, p.pane_id)
end

-- Prompt for a name (Enter accepts the default, <Esc> cancels), then spawn.
function M.spawn_prompt(kind, where)
  vim.ui.input({ prompt = ("Name for %s agent: "):format(kind), default = default_name(kind) }, function(name)
    if name then
      M.spawn(kind, where, vim.trim(name))
    end
  end)
end

-- Rename an agent buffer's agent: herdr agent name, tab label, buffer name.
-- Sets vim.b.herdr_agent before renaming the buffer so the BufFilePost
-- autocmd sees the names already match and doesn't recurse.
function M.rename(new, buf)
  buf = buf or vim.api.nvim_get_current_buf()
  local pane, tab, old = vim.b[buf].herdr_pane, vim.b[buf].herdr_tab, vim.b[buf].herdr_agent
  if not pane then
    return notify("not in a herdr agent buffer", vim.log.levels.WARN)
  end
  if not new or new == "" or new == old then
    pcall(vim.api.nvim_buf_set_name, buf, "herdr://" .. (old or ""))
    return
  end
  local _, err = herdr({ "agent", "rename", pane, new })
  if err then
    -- keep nvim and herdr in sync: put the old buffer name back
    pcall(vim.api.nvim_buf_set_name, buf, "herdr://" .. (old or ""))
    return notify("rename failed: " .. err, vim.log.levels.ERROR)
  end
  if tab then
    herdr({ "tab", "rename", tab, new })
  end
  vim.b[buf].herdr_agent = new
  pcall(vim.api.nvim_buf_set_name, buf, "herdr://" .. new)
  if M.last and M.last.pane == pane then
    M.last.name = new
  end
  notify("renamed to " .. new)
end

function M.attach(name, where)
  local info, err = herdr({ "agent", "get", name })
  if not info then
    return notify(("no agent %s: %s"):format(name, tostring(err)), vim.log.levels.ERROR)
  end
  local a = info.agent
  open_term(
    { "herdr", "terminal", "attach", a.terminal_id, "--takeover" },
    { name = a.name or name, pane = a.pane_id, tab = a.tab_id },
    where
  )
end

function M.kill(name)
  local tab_id
  if name and name ~= "" then
    local info, err = herdr({ "agent", "get", name })
    if not info then
      return notify(tostring(err), vim.log.levels.ERROR)
    end
    tab_id = info.agent.tab_id
  else
    tab_id = vim.b.herdr_tab or (M.last and M.last.tab)
  end
  if not tab_id then
    return notify("no agent to kill", vim.log.levels.WARN)
  end
  local _, err = herdr({ "tab", "close", tab_id })
  if err then
    notify(err, vim.log.levels.ERROR)
  end
end

-- Send the visual selection with file:line context. Uses `pane send-text`
-- (server-side), which avoids the attach client's multiline-paste bug and
-- does not submit.
function M.send_selection()
  local pane = vim.b.herdr_pane or (M.last and M.last.pane)
  if not pane then
    return notify("no agent yet; run :HerdrAgent", vim.log.levels.WARN)
  end
  -- Refuse if the agent has exited: the pane would be a bare shell, and
  -- send-text would run the selection as shell commands.
  if not herdr({ "agent", "get", pane }) then
    return notify(("no live agent in %s; not sending"):format(pane), vim.log.levels.WARN)
  end
  local vpos, cpos = vim.fn.getpos("v"), vim.fn.getpos(".")
  local lines = vim.fn.getregion(vpos, cpos, { type = vim.fn.mode() })
  local l1, l2 = math.min(vpos[2], cpos[2]), math.max(vpos[2], cpos[2])
  local text = ("%s:%d-%d\n```%s\n%s\n```\n"):format(
    vim.fn.expand("%:."), l1, l2, vim.bo.filetype, table.concat(lines, "\n")
  )
  vim.system({ "herdr", "pane", "send-text", pane, text })
  vim.api.nvim_feedkeys(vim.keycode("<Esc>"), "n", false)
end

local function complete_agents()
  local list = herdr({ "agent", "list" })
  local names = {}
  for _, a in ipairs(list and list.agents or {}) do
    table.insert(names, a.name or a.pane_id)
  end
  return names
end

-- Split :HerdrAgent args: first is the kind, split words pick the window,
-- anything else is the name. e.g. `:HerdrAgent claude review vsplit`
local WHERES = { split = "split", vsplit = "vsplit", tab = "tabnew" }
local function parse_spawn_args(fargs)
  local kind, where, name = fargs[1], nil, nil
  for i = 2, #fargs do
    if WHERES[fargs[i]] then
      where = WHERES[fargs[i]]
    else
      name = fargs[i]
    end
  end
  return kind, where, name
end

function M.setup()
  local wheres = vim.tbl_keys(WHERES)
  vim.api.nvim_create_user_command("HerdrAgent", function(o)
    M.spawn(parse_spawn_args(o.fargs))
  end, {
    nargs = "*",
    complete = function(_, line)
      return #vim.split(line, "%s+") <= 2 and { "claude", "codex" } or wheres
    end,
  })
  vim.api.nvim_create_user_command("HerdrAttach", function(o)
    M.attach(o.fargs[1], WHERES[o.fargs[2] or ""])
  end, {
    nargs = "+",
    complete = function(_, line)
      return #vim.split(line, "%s+") <= 2 and complete_agents() or wheres
    end,
  })
  vim.api.nvim_create_user_command("HerdrRename", function(o)
    M.rename(o.args)
  end, { nargs = 1 })
  vim.api.nvim_create_user_command("HerdrKill", function(o)
    M.kill(o.fargs[1])
  end, { nargs = "?", complete = complete_agents })

  -- `:file newname` on an agent buffer renames the herdr agent too.
  vim.api.nvim_create_autocmd("BufFilePost", {
    group = vim.api.nvim_create_augroup("herdr_agent_rename", { clear = true }),
    callback = function(ev)
      if not vim.b[ev.buf].herdr_pane then
        return
      end
      local full = vim.api.nvim_buf_get_name(ev.buf)
      -- `:f foo` gives an absolute path; `:f herdr://foo` keeps the prefix
      local new = full:match("^herdr://(.+)$") or vim.fn.fnamemodify(full, ":t")
      if new ~= vim.b[ev.buf].herdr_agent then
        vim.schedule(function()
          M.rename(new, ev.buf)
        end)
      elseif full ~= "herdr://" .. new then
        -- same agent name, different spelling (e.g. an absolute path): tidy it
        vim.schedule(function()
          pcall(vim.api.nvim_buf_set_name, ev.buf, "herdr://" .. new)
        end)
      end
    end,
  })

  local map = vim.keymap.set
  map("n", "<leader>hc", function() M.spawn_prompt("claude") end, { desc = "Herdr: new Claude" })
  map("n", "<leader>hx", function() M.spawn_prompt("codex") end, { desc = "Herdr: new Codex" })
  map("n", "<leader>hv", function() M.spawn_prompt("claude", "vsplit") end, { desc = "Herdr: new Claude (vsplit)" })
  map("x", "<leader>hs", M.send_selection, { desc = "Herdr: send selection" })
end

return M
