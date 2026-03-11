#!/usr/bin/env bash

set -euo pipefail

echo "Installing Neovim and dependencies..."

INSTALL_CPP_TOOLING="${INSTALL_CPP_TOOLING:-1}"

APT_PACKAGES=(neovim git curl tmux nodejs npm xclip)
if [[ "$INSTALL_CPP_TOOLING" == "1" ]]; then
    APT_PACKAGES+=(clangd cmake)
fi

# Install Neovim if not installed
if ! command -v nvim &> /dev/null || ! command -v tmux &> /dev/null || ! command -v npm &> /dev/null || ! command -v xclip &> /dev/null || { [[ "$INSTALL_CPP_TOOLING" == "1" ]] && { ! command -v clangd &> /dev/null || ! command -v cmake &> /dev/null; }; }; then
    sudo apt update
    sudo apt install -y "${APT_PACKAGES[@]}"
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
bash "$SCRIPT_DIR/ensure_local_bin_path.sh"
bash "$SCRIPT_DIR/install_cpp_debug_adapter.sh"

# Bootstrap lazy.nvim if needed
LAZY_PATH=~/.local/share/nvim/lazy/lazy.nvim
if [ ! -d "$LAZY_PATH" ]; then
    git clone https://github.com/folke/lazy.nvim "$LAZY_PATH"
fi

"$SCRIPT_DIR/install_ai_clis.sh"

echo "Setup complete. Run 'nvim' to start or 'nvim-workspace' for the tmux layout."
echo "Tmux config installed at ~/.tmux.conf and ~/.config/tmux/tmux.conf."
if [[ "$INSTALL_CPP_TOOLING" == "1" ]]; then
    echo "C/C++ tooling install includes clangd and cmake."
fi
echo "If this shell still says 'nwai: command not found', run: export PATH=\"\$HOME/.local/bin:\$PATH\""
