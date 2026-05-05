# Troubleshooting

This file captures the failure modes that are most likely to come up when asking questions about this setup.

## Setup entrypoints

- `setup.sh`: chooses the OS-specific installer
- `setup/install_linux.sh`
- `setup/install_mac.sh`
- `setup/install_windows.ps1`
- `setup/install_ai_clis.sh`

## Tmux launcher entrypoints

- `bin/nvim-workspace` -> `scripts/nvim_tmux_workspace.sh`
- `bin/nwai` -> `scripts/nvim_tmux_workspace.sh --project-assistant`
- `bin/nwt` -> `scripts/tmux_toggle_assistant_pane.sh`

## Common issues

### `nwai` or `nvim-workspace` says `command not found`

Likely cause: the launcher symlink exists under `~/.local/bin`, but your current
shell has not picked up that directory on `PATH` yet.

Check:

- `ls -l ~/.local/bin/nwai ~/.local/bin/nvim-workspace`
- `printf '%s\n' "$PATH"`

Immediate fix for the current shell:

`export PATH="$HOME/.local/bin:$PATH"`

Persistent fix:

- rerun `./setup.sh` on a version of this repo that includes `setup/ensure_local_bin_path.sh`
- or add `export PATH="$HOME/.local/bin:$PATH"` to your shell startup file manually

### `:Telescope live_grep` does nothing or errors

Likely cause: `rg` is missing.

Where it shows up:

- startup warning from `lua/alex/check_dependencies.lua`
- `<leader>fg`

### `:DiffviewOpen` or Git hunk commands fail

Likely causes:

- plugins have not been installed yet after a config change
- `git` is missing from `PATH`
- the current file is not inside a Git worktree

Try:

- `<leader>rp` or `:Lazy sync`
- `:checkhealth`
- `git status` in the project root

### LSP commands like `gd` or `gr` do not work

Likely causes:

- Neovim is older than 0.10, so `nvim-lspconfig` is skipped
- `clangd` is not installed
- the project does not expose compile flags cleanly
- `compile_commands.json` is missing or stale

Relevant files:

- `lua/alex/lazy.lua`
- `lua/alex/options.lua`
- `lua/alex/check_dependencies.lua`
- `setup/install_linux.sh`
- `setup/install_mac.sh`
- `setup/install_windows.ps1`

### Startup says `nvim-lspconfig requires Nvim version 0.10`

Likely cause: Neovim is too old for the currently pinned `nvim-lspconfig`.

Current behavior in this repo:

- Neovim 0.10+ loads the LSP plugin normally
- Neovim 0.9.x skips LSP setup and shows a warning instead of crashing startup

Check:

- `nvim --version`

### Saving a Lua file errors or silently fails to format

Likely cause: the config hardcodes Stylua to:

`/usr/local/bin/stylua`

If Stylua is installed elsewhere, format-on-save will not work until the path is changed.

Relevant file:

- `init.lua`

### DAP debugging is configured but cannot launch

Likely cause: `OpenDebugAD7` is not found under:

`~/.vscode/extensions/ms-vscode.cpptools-*/debugAdapters/bin/OpenDebugAD7`

The C/C++ DAP adapter is discovered dynamically from that VS Code extension path.
If it is missing, Neovim still starts; only C/C++ DAP launch/attach is disabled.

Relevant file:

- `lua/alex/dap.lua`
- `setup/install_cpp_debug_adapter.sh`

### Setup did not install `OpenDebugAD7`

Likely cause: setup only auto-installs `ms-vscode.cpptools` when a VS Code CLI
is already available as `code` or `code-insiders`.

Check:

- `command -v code`
- `command -v code-insiders`
- `code --list-extensions | grep ms-vscode.cpptools`

Manual fix after VS Code is installed:

- `code --install-extension ms-vscode.cpptools --force`

### ROS 2 attach cannot find a process

Likely causes:

- target process is not running with `--ros-args`
- the process is a filtered-out helper such as `ros2 launch`, `ros2 bag`, or the `ros2` CLI

Relevant file:

- `lua/alex/dap.lua`

### `<leader>tz` says tmux is not detected

Likely cause: Neovim is not running inside a tmux session, so pane zoom toggling cannot work.

Relevant files:

- `lua/alex/keymaps.lua`
- `scripts/tmux_toggle_assistant_pane.sh`

### `nvim-workspace` opens, but the assistant pane is wrong

The launcher behavior is:

- assistant defaults to `codex` if available
- otherwise it falls back to `opencode`
- if neither exists, it exits with an error
- assistant pane defaults to the `NeoVimSetup` repo, not the project path

Relevant file:

- `scripts/nvim_tmux_workspace.sh`

### `nwai` opens two assistants, but in the wrong directories

The dual-assistant behavior is:

- the top assistant pane opens in the requested project/workspace directory
- the bottom assistant pane opens in the configured assistant directory
- if no `--assistant-dir` is provided, that bottom pane defaults to this repo

Relevant file:

- `scripts/nvim_tmux_workspace.sh`

### `nw` or `nwai` exits with `size missing`

Likely cause: the dual-assistant launcher path is calling tmux with an invalid nested split-size flag.

Check:

- this repo is updated to a version where `scripts/nvim_tmux_workspace.sh` creates the nested assistant split with `tmux split-window -l 50%`
- `tmux -V` works and the installed tmux is the one you expect on `PATH`

Relevant file:

- `scripts/nvim_tmux_workspace.sh`

### `nvim-workspace` opens the project, but not the file tree how you expect

Behavior is path-dependent:

- if the argument is a directory, Neovim runs `nvim '+NvimTreeOpen' '+wincmd p'`
- if the argument is a file, Neovim opens that file and then opens the tree

Relevant file:

- `scripts/nvim_tmux_workspace.sh`

### Header/source swap misses the file you expect

There are two switching systems:

- manual `<leader>sf` logic in `lua/alex/keymaps.lua`
- projectionist heuristics in `lua/alex/projectionist.lua`

The manual swap expects a project layout with `src/` and `include/`.

### Session restore commands are confusing

There are two groups of mappings:

- `<leader>rs` / `<leader>rl` from `lua/alex/keymaps.lua`
- `<leader>qs`, `<leader>ql`, `<leader>qd` from the `persistence.nvim` plugin config in `lua/alex/lazy.lua`

Both target persistence/session restore behavior.

### Reloading config does not pick up a new plugin

`<leader>rc` only re-runs `init.lua` in the current process.

If you changed the plugin list in `lua/alex/lazy.lua`, run:

- `<leader>rp` or `:Lazy sync`

If the plugin was just installed and commands still are not available, quit only Neovim with
`:qa` and relaunch `nvim` in the same tmux pane. You do not need to recreate the tmux session.

## Good files to inspect first during debugging

- `init.lua`
- `lua/alex/keymaps.lua`
- `lua/alex/lazy.lua`
- `lua/alex/dap.lua`
- `scripts/nvim_tmux_workspace.sh`

## Short environment checklist

If someone asks why part of the setup does not work, check:

1. Is Neovim actually using this repo as `~/.config/nvim`?
2. Is the missing behavior from Neovim config, a plugin, or the tmux launcher?
3. Is Neovim at least `0.10` if the issue is LSP-related?
4. Are external commands installed: `rg`, `clangd`, `cmake`, `git`, `tmux`, `codex`, `opencode`?
5. Is `/usr/local/bin/stylua` present?
6. Is the VS Code C++ debug adapter installed?
7. If setup was expected to install it, was `code` or `code-insiders` on `PATH` at setup time?
