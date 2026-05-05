# NeoVimSetup

Neovim config plus bootstrap scripts for reproducing the same setup on new machines.

## Requirements

- Neovim 0.11+

## Install

Run:

```bash
./setup.sh
```

That installs the core dependencies, symlinks this repo to `~/.config/nvim`, bootstraps
`lazy.nvim`, installs Codex and OpenCode CLIs, and installs a launcher at
`~/.local/bin/nvim-workspace` plus short aliases at `~/.local/bin/nw`,
`~/.local/bin/nwai`, and `~/.local/bin/nwt`.
It also installs the repo-managed tmux config to `~/.tmux.conf` and
`~/.config/tmux/tmux.conf`.
On Linux and macOS, setup also adds `~/.local/bin` to `~/.profile`, `~/.bashrc`,
and `~/.zshrc` if that export is missing.
By default, setup also installs `clangd` and `cmake`. If a VS Code CLI
(`code` or `code-insiders`) is already installed, setup also installs the
`ms-vscode.cpptools` extension so `OpenDebugAD7` is available for C/C++ DAP.

Neovim 0.10 or newer is required for the repo's LSP setup via `nvim-lspconfig`.
On Neovim 0.9.x, the rest of the config still loads, but LSP support is skipped
with a warning instead of crashing startup.

If you want to skip one or both AI CLIs during setup:

```bash
INSTALL_CODEX=0 ./setup.sh
INSTALL_OPENCODE=0 ./setup.sh
INSTALL_CODEX=0 INSTALL_OPENCODE=0 ./setup.sh
```

If `codex` or `opencode` is already on your `PATH`, setup checks the installed version and
only upgrades when it is below the target version. By default, the target is the latest npm
package version. To force a reinstall:

```bash
FORCE_INSTALL_CODEX=1 ./setup.sh
FORCE_INSTALL_OPENCODE=1 ./setup.sh
```

To pin a minimum version instead of always targeting the latest npm release:

```bash
MIN_CODEX_VERSION=0.28.0 ./setup.sh
MIN_OPENCODE_VERSION=0.6.4 ./setup.sh
```

If you want to skip C/C++ tooling or the VS Code debug adapter:

```bash
INSTALL_CPP_TOOLING=0 ./setup.sh
INSTALL_CPPDBG=0 ./setup.sh
INSTALL_CPP_TOOLING=0 INSTALL_CPPDBG=0 ./setup.sh
```

## CLI login

After install, authenticate each tool once:

```bash
codex --login
opencode
```

For OpenCode, run `/connect` inside the TUI and choose your provider.

The CLI installers use a user-local npm prefix by default:

```bash
~/.local/bin
```

If that directory is not already on your `PATH`, add this to your shell config:

```bash
export PATH="$HOME/.local/bin:$PATH"
```

If you ran `./setup.sh` in your current shell and commands like `nwai` still say
`command not found`, apply it immediately with:

```bash
export PATH="$HOME/.local/bin:$PATH"
```

## Repo guides

For fast orientation when working on this repo, start with:

- `AGENTS.md`
- `CONFIG_OVERVIEW.md`
- `TROUBLESHOOTING.md`

## Tmux workspace launcher

Use:

```bash
nvim-workspace [path]
nw [path]
nwai [path]
nwt
```

That creates a tmux workspace with:

- Neovim in the main editable pane
- `codex` or `opencode` in a second pane

Defaults:

- assistant pane on the right
- assistant pane width at 15%
- assistant selection defaults to `codex` if installed, otherwise `opencode`
- assistant working directory defaults to this `NeoVimSetup` repo

`nwai [path]` uses the same layout, but splits the assistant side into two equal
stacked panes:

- top assistant pane opens in the requested project/workspace directory
- bottom assistant pane opens in this `NeoVimSetup` repo

Neovim opens in the `[path]` you pass to `nw`, while the assistant pane opens in
the assistant directory.

To hide/show the assistant pane after launch:

- Run `nwt` inside the tmux session
- Or in Neovim, use `<leader>tz`

Tracked tmux bindings live in:

- `tmux/.tmux.conf`

That file defines the pane navigation and copy-mode behavior used by this setup, including:

- `Ctrl-h/j/k/l` to move between tmux panes
- `Ctrl-b` then `[` to enter tmux copy mode
- `v` then `y` in copy mode to copy selected text

Clipboard copy uses `pbcopy` on macOS and `xclip` on Linux.

Examples:

```bash
nvim-workspace
nw
nwai
nwt
nvim-workspace ~/src/my-project --assistant codex
nvim-workspace . --assistant opencode --layout right --size 15
nvim-workspace . --assistant-dir ~/notes/neovim-help
nwai ~/src/my-project
```

Options:

- `--assistant codex|opencode|auto`
- `--assistant-dir DIR`
- `--layout bottom|right`
- `--size N`
- `--session NAME`
- `--project-assistant`

## Visual Git review in Neovim

The config includes:

- `diffview.nvim` for side-by-side Git diffs and file history
- `gitsigns.nvim` for inline hunk markers in the sign column

Useful mappings:

- `<leader>gv`: open a repo diff view
- `<leader>gh`: open Git history for the current file
- `<leader>gq`: close the diff view tab
- `<leader>gn` / `<leader>gp`: jump to next/previous Git hunk
- `<leader>gb`: preview the current Git hunk

These operate on tracked Git content, so ignored files are naturally excluded from the view.

## Reloading Neovim inside tmux

You do not need to restart tmux.

- For normal config edits, use `<leader>rc` to reload `init.lua` in the current Neovim session.
- For plugin changes, use `<leader>rp` or `:Lazy sync`.
- If a newly installed plugin still does not expose its commands, quit only Neovim with `:qa`
  and start `nvim` again in the same tmux pane.
