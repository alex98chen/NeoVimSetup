#!/usr/bin/env bash

set -e

echo "Installing Neovim and dependencies..."

# Install Neovim if not installed
if ! command -v nvim &> /dev/null || ! command -v tmux &> /dev/null || ! command -v npm &> /dev/null || ! command -v xclip &> /dev/null; then
    sudo apt update
    sudo apt install -y neovim git curl tmux nodejs npm xclip
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"

# Create config symlink
mkdir -p ~/.config
ln -sfn "$CONFIG_DIR" ~/.config/nvim
mkdir -p ~/.config/tmux
ln -sfn "$CONFIG_DIR/tmux/.tmux.conf" ~/.tmux.conf
ln -sfn "$CONFIG_DIR/tmux/.tmux.conf" ~/.config/tmux/tmux.conf

# Install launcher
mkdir -p ~/.local/bin
ln -sfn "$CONFIG_DIR/bin/nvim-workspace" ~/.local/bin/nvim-workspace
ln -sfn "$CONFIG_DIR/bin/nvim-workspace" ~/.local/bin/nw
ln -sfn "$CONFIG_DIR/bin/nwai" ~/.local/bin/nwai
ln -sfn "$CONFIG_DIR/bin/nwt" ~/.local/bin/nwt
chmod +x "$CONFIG_DIR/bin/nvim-workspace" "$CONFIG_DIR/bin/nwai" "$CONFIG_DIR/bin/nwt" "$CONFIG_DIR/scripts/nvim_tmux_workspace.sh" "$CONFIG_DIR/scripts/tmux_toggle_assistant_pane.sh"

# Bootstrap lazy.nvim if needed
LAZY_PATH=~/.local/share/nvim/lazy/lazy.nvim
if [ ! -d "$LAZY_PATH" ]; then
    git clone https://github.com/folke/lazy.nvim "$LAZY_PATH"
fi

"$SCRIPT_DIR/install_ai_clis.sh"

echo "Setup complete. Run 'nvim' to start or 'nvim-workspace' for the tmux layout."
echo "Tmux config installed at ~/.tmux.conf and ~/.config/tmux/tmux.conf."
