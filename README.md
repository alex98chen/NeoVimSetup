# NeoVimSetup

Neovim config plus bootstrap scripts for reproducing the same setup on new machines.

## Install

Run:

```bash
./setup.sh
```

That installs the core dependencies, symlinks this repo to `~/.config/nvim`, bootstraps
`lazy.nvim`, installs Codex and OpenCode CLIs, and installs a launcher at
`~/.local/bin/nvim-workspace` plus short aliases at `~/.local/bin/nw` and `~/.local/bin/nwt`.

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

## Tmux workspace launcher

Use:

```bash
nvim-workspace [path]
nw [path]
nwt
```

That creates a tmux workspace with:

- Neovim in the main editable pane
- `codex` or `opencode` in a second pane

Defaults:

- assistant pane on the right
- assistant pane width at 20%
- assistant selection defaults to `codex` if installed, otherwise `opencode`
- assistant working directory defaults to this `NeoVimSetup` repo

Neovim opens in the `[path]` you pass to `nw`, while the assistant pane opens in
the assistant directory.

To hide/show the assistant pane after launch:

- Run `nwt` inside the tmux session
- Or in Neovim, use `<leader>tz`

Examples:

```bash
nvim-workspace
nw
nwt
nvim-workspace ~/src/my-project --assistant codex
nvim-workspace . --assistant opencode --layout right --size 20
nvim-workspace . --assistant-dir ~/notes/neovim-help
```

Options:

- `--assistant codex|opencode|auto`
- `--assistant-dir DIR`
- `--layout bottom|right`
- `--size N`
- `--session NAME`
