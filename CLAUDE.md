# Neovim Configuration

This is a personal Neovim config built on **LazyVim** (v8 starter template). The owner is learning vim/neovim/lazyvim and Lua — always explain what changes do and why, using this as a teaching opportunity.

## Project Structure

```
init.lua                    # Entry point — just loads config.lazy
lua/
  config/
    lazy.lua                # lazy.nvim bootstrap + plugin spec loading
    options.lua             # Vim options, diagnostics, LSP settings
    keymaps.lua             # Custom keybindings (loaded on VeryLazy)
    autocmds.lua            # Autocommands (currently empty/default)
  plugins/
    bufferline.lua          # Always-visible buffer tabs
    completion.lua          # blink.cmp: Tab accepts, Enter does nothing
    lualine.lua             # Status info in winbar (no bottom statusline)
    python.lua              # basedpyright + ruff LSP config
    telescope.lua           # Telescope using rg with hidden files
    example.lua             # LazyVim example spec (disabled, reference only)
```

## Key Design Decisions

- **No bottom statusline** — `laststatus=0` with lualine moved entirely to the winbar
- **Autoformat disabled** — `vim.g.autoformat = false`
- **Absolute line numbers** — `number=true`, `relativenumber=false`
- **Snacks animations disabled** — `vim.g.snacks_animate = false`
- **Inlay hints enabled** globally
- **Tab to accept** completions (blink.cmp), Enter key does nothing in completion menu
- **Snacks explorer** opens automatically on session restore (Persistence plugin)

## LazyVim Extras Enabled

Configured in `lazyvim.json`:
- `lazyvim.plugins.extras.lang.clangd` — C/C++ support
- `lazyvim.plugins.extras.lang.json` — JSON + SchemaStore
- `lazyvim.plugins.extras.lang.python` — Python support

## Custom Keymaps

| Key | Mode | Action |
|-----|------|--------|
| `<leader>b1`–`b9` | normal | Go to buffer 1–9 (BufferLine) |
| `<leader>w1`–`w9` | normal | Go to window 1–9 |
| `<leader>fF` | normal | Find files from home directory |
| `<leader>fP` | normal | Copy current file's absolute path to clipboard |
| `<leader>ue` | normal | Toggle diagnostics between errors-only and all |

## Python Setup

- LSP: **basedpyright** with standard type checking + inlay hints (return types, variable types, call argument names, pytest params)
- Linter/Formatter: **ruff** with 120-char line length

## Coding Conventions

- **Lua formatting**: StyLua — 2-space indentation, 120 column width (see `stylua.toml`)
- **Plugin specs**: One file per plugin concern in `lua/plugins/`, each returning a table
- **LazyVim patterns**: Override via `opts` tables or `opts` functions; use `import` for extras
- Follow existing patterns when adding new plugin configs

## Working With This Config

- Run `:Lazy` inside Neovim to manage plugins (install, update, clean)
- Run `:Mason` to manage LSP servers, formatters, and linters
- `lazy-lock.json` is the plugin lockfile — commit it to pin versions
- `example.lua` is disabled (`if true then return {} end`) and kept as reference
- `options.lua.save` appears to be an editor swap/backup file and can likely be deleted

## Terminal: Ghostty

Config lives at `~/.config/ghostty/config`. Relevant to Neovim because of custom keybinds:

- **`Cmd+Escape`** sends `Ctrl-\ Ctrl-N` (`^\^N`) — exits terminal mode in Neovim (also sends SIGQUIT to non-Neovim terminals, be aware). **BROKEN since macOS Tahoe** — the key combo is not reaching Ghostty/Neovim. Needs investigation (may be an OS-level key grab, a Ghostty compatibility issue, or require a different encoding).
- **`Ctrl+Escape`** also sends `Ctrl-\ Ctrl-N` (`\x1c\x0e`) — same purpose, fallback binding (use this one for now)
- **`Cmd+Shift+Escape`** is bound but sends empty text (effectively a no-op / swallows the key)

These bindings matter when using Neovim's built-in `:terminal` — without them, there's no easy way to escape back to normal mode from a terminal buffer. Changes to Ghostty keybinds can break the Neovim terminal workflow.

`config.save` in the Ghostty dir is a backup of a previous config version.

## Git

- Single branch (`main`), one initial commit so far
- Commit messages should be lowercase, concise descriptions of what changed
