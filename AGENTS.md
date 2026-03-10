# AGENTS.md

This file is the fastest way for an agent to orient itself in this repo.

## Purpose

This repository manages:

- the Neovim configuration linked to `~/.config/nvim`
- setup/bootstrap scripts for Linux, macOS, and Windows
- the tmux-based `nvim-workspace` launcher
- the dual-assistant `nwai` launcher alias
- the repo-managed tmux config linked to `~/.tmux.conf` and `~/.config/tmux/tmux.conf`

## Read This First

For most questions, inspect files in this order:

1. `README.md`
2. `CONFIG_OVERVIEW.md`
3. `TROUBLESHOOTING.md`
4. `lua/alex/keymaps.lua`
5. `lua/alex/lazy.lua`
6. `scripts/nvim_tmux_workspace.sh`
7. `tmux/.tmux.conf`

## Source Of Truth By Area

- Setup entrypoint: `setup.sh`
- Linux install: `setup/install_linux.sh`
- macOS install: `setup/install_mac.sh`
- Windows install: `setup/install_windows.ps1`
- AI CLI install/update logic: `setup/install_ai_clis.sh`
- Neovim startup: `init.lua`
- Editor options: `lua/alex/options.lua`
- Plugin definitions/config: `lua/alex/lazy.lua`
- Keymaps: `lua/alex/keymaps.lua`
- Dependency checks: `lua/alex/check_dependencies.lua`
- Header/source alternates: `lua/alex/projectionist.lua`
- DAP config/helpers: `lua/alex/dap.lua`, `lua/alex/dap_helpers.lua`
- Tmux workspace launcher: `scripts/nvim_tmux_workspace.sh`
- Tmux zoom toggle helper: `scripts/tmux_toggle_assistant_pane.sh`
- Repo-managed tmux bindings: `tmux/.tmux.conf`
- Keymap quick reference: `nvim_keymap_cheatsheet.md`

## Important Behavior

- `nw` and `nvim-workspace` create a tmux session/window with Neovim in one pane and `codex` or `opencode` in the other.
- `nwai` creates the same layout but splits the assistant side into a top project assistant pane and a bottom repo assistant pane.
- The assistant pane defaults to this repo, not the target project directory.
- The launcher prefers `codex`; it falls back to `opencode`.
- The launcher starts `codex` with `--no-alt-screen`.
- Neovim-to-tmux pane movement is defined in `lua/alex/keymaps.lua`.
- Tmux pane movement, copy mode, and clipboard behavior are defined in `tmux/.tmux.conf`.

## Maintenance Rule

Keep this file current.

When a change modifies setup, keybindings, launcher behavior, dependency expectations, default paths, or the recommended files-to-read order:

- update `AGENTS.md` in the same branch
- update `README.md`, `CONFIG_OVERVIEW.md`, or `TROUBLESHOOTING.md` too if user-facing behavior changed

Do not leave behavior changes undocumented.

## When Answering Questions

- Prefer `lua/alex/keymaps.lua` over the cheat sheet for keybinding truth.
- Prefer script files over README examples when behavior details matter.
- Check whether the worktree is already dirty before changing files.
- Do not assume home-directory dotfiles are tracked here unless the repo contains them.
