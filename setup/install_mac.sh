#!/usr/bin/env bash

set -e

echo "Installing Neovim and dependencies..."

# Install Homebrew if not installed
if ! command -v brew &> /dev/null; then
    echo "Installing Homebrew..."
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi

# Install Neovim and CLI prerequisites
brew install neovim git tmux node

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

# Bootstrap lazy.nvim
LAZY_PATH=~/.local/share/nvim/lazy/lazy.nvim
if [ ! -d "$LAZY_PATH" ]; then
    git clone https://github.com/folke/lazy.nvim "$LAZY_PATH"
fi

"$SCRIPT_DIR/install_ai_clis.sh"

echo "Setup complete. Run 'nvim' to start or 'nvim-workspace' for the tmux layout."
echo "Tmux config installed at ~/.tmux.conf and ~/.config/tmux/tmux.conf."
