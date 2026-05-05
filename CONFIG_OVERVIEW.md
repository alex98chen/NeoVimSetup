# Neovim Config Overview

This file is the fastest way to understand how this config is put together.

## Startup flow

Neovim starts from `init.lua`, then loads modules in this order:

1. `alex.check_dependencies`
2. `alex.options`
3. `alex.lazy`
4. `alex.projectionist`
5. `alex.dap_helpers`
6. `alex.keymaps`

After that, `init.lua`:

- sets `nightfox` as the colorscheme
- forces several UI backgrounds to transparent
- auto-formats `*.lua` files on save using `/usr/local/bin/stylua`
- ignores common build/install output in file completion
- runs `:checktime` on focus/buffer enter
- adds a `:Cheatsheet` command that opens `nvim_keymap_cheatsheet.md`

## Key files

- `init.lua`: entrypoint and editor-wide autocmds/commands
- `lua/alex/options.lua`: basic editor options
- `lua/alex/lazy.lua`: plugin definitions and plugin-specific config
- `lua/alex/keymaps.lua`: custom keymaps
- `lua/alex/check_dependencies.lua`: startup warnings for missing external tools
- `lua/alex/dap.lua`: `nvim-dap` adapter/config for C/C++ and ROS 2 attach
- `lua/alex/dap_helpers.lua`: GTest-under-cursor helper
- `lua/alex/projectionist.lua`: header/source alternates
- `nvim_keymap_cheatsheet.md`: quick reference, but `lua/alex/keymaps.lua` is the real source of truth

## Installed plugin groups

### Navigation and UI

- `nvim-telescope/telescope.nvim`: file search, grep, buffers, help
- `nvim-tree/nvim-tree.lua`: file tree sidebar
- `nvim-lualine/lualine.nvim`: statusline
- `folke/which-key.nvim`: leader-key hints
- `akinsho/toggleterm.nvim`: terminal pane inside Neovim
- `nvim-treesitter/nvim-treesitter`: syntax/tree parsing
- `lewis6991/gitsigns.nvim`: inline Git hunk signs and hunk preview
- `sindrets/diffview.nvim`: Git diff and file-history views in tabs/splits
- `EdenEast/nightfox.nvim` and `folke/tokyonight.nvim`: themes

### Language and completion

- `neovim/nvim-lspconfig`: currently configures `clangd` and `cmake` when running on Neovim 0.10+
- `hrsh7th/nvim-cmp` plus snippet/path/buffer/LSP sources
- `L3MON4D3/LuaSnip`: snippets

### Sessions and project structure

- `folke/persistence.nvim`: restore current or last session
- `tpope/vim-projectionist`: alternate header/source handling

### Debugging

- `mfussenegger/nvim-dap`
- `rcarriga/nvim-dap-ui`
- `theHamsta/nvim-dap-virtual-text`
- `nvim-neotest/nvim-nio`

## External dependencies this config expects

Checked on startup:

- `rg`: Telescope live grep
- `clangd`: C/C++ LSP
- `cmake`: generating `compile_commands.json`
- `git`: plugin bootstrap/update
- `tmux`: workspace launcher and pane toggling
- `codex`: optional assistant pane
- `opencode`: optional assistant pane

Also effectively required by current config:

- `/usr/local/bin/stylua`: Lua auto-format-on-save hardcodes this path
- `nvim`: for the tmux workspace launcher
- Neovim 0.10+: required for `nvim-lspconfig` support
- `OpenDebugAD7` from the VS Code C++ extension: needed only for DAP C/C++ debugging

Setup behavior:

- Linux setup installs `clangd` and `cmake` with `apt` by default
- macOS setup installs `cmake` and Homebrew `llvm`, then symlinks `clangd` into `~/.local/bin`
- Windows setup installs `llvm` and `cmake` with Chocolatey by default
- Unix and Windows setup attempt `ms-vscode.cpptools` installation only when `code` or `code-insiders` is already available

## Important workflows

### Tmux launcher modes

- `nw` / `nvim-workspace`: Neovim plus one assistant pane
- `nwai`: Neovim plus two assistant panes on the right side
- in `nwai`, the top assistant uses the opened project directory and the bottom assistant uses this repo
- default assistant pane size is `15` percent unless overridden with `--size`

### Search and navigation

- `<leader>ff`: find files
- `<leader>fg`: live grep
- `<leader>fb`: buffers
- `<leader>fh`: help tags
- `<leader>gv`: open Diffview against the current repo
- `<leader>gh`: open Diffview file history for the current file
- `<leader>gq`: close Diffview
- `<leader>gn` / `<leader>gp`: jump between Git hunks in the current buffer
- `<leader>gb`: preview the current Git hunk
- `<leader>sb`: toggle file tree

### Reload workflow

- `<leader>rc`: re-run `init.lua` inside the current Neovim session
- `<leader>rp`: run `:Lazy sync` after plugin list/config changes
- restarting Neovim does not require restarting tmux; quit only the editor process in its pane

### Splits and tmux

- `sh/sj/sk/sl`: move between Neovim splits
- `<leader>sh/<leader>sj/<leader>sk/<leader>sl`: move across Neovim and tmux panes
- `<leader>tz`: zoom/unzoom the current tmux pane from inside Neovim

### C/C++ workflow

- `gd/gD/gi/gr`: LSP navigation
- `<leader>sf`: swap header/source by project structure
- projectionist alternates are also configured for `*.h`, `*.cpp`, `*.cc`, `*.c`

### Debugging workflow

- `<leader>dc`: continue
- `<leader>db`: toggle breakpoint
- `<leader>ds/<leader>di/<leader>do`: step over/into/out
- `<leader>dp`: pause
- `<leader>dt`: run the GTest under cursor
- `<leader>du`: toggle DAP UI
- `<leader>dq`: terminate and close DAP UI

## Assumptions baked into the config

- Main language focus is C/C++.
- Some workflows assume ROS 2 processes using `--ros-args`.
- Header/source switching assumes a conventional `src/` and `include/` layout.
- The launcher is designed around tmux plus an AI CLI pane.
- Transparent backgrounds are intentional and set manually after colorscheme load.
- Visual Git review is built around `diffview.nvim` for full diffs and `gitsigns.nvim` for inline hunks.

## If a future answer seems wrong

Check these first:

- `lua/alex/keymaps.lua` for actual key behavior
- `lua/alex/lazy.lua` for actual plugin list and plugin config
- `init.lua` for autocmds and commands that affect editor behavior globally
