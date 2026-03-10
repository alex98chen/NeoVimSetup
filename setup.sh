#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

OS="$(uname -s)"
case "$OS" in
    Linux*)     "$SCRIPT_DIR/setup/install_linux.sh" ;;
    Darwin*)    "$SCRIPT_DIR/setup/install_mac.sh" ;;
    MINGW*|MSYS*|CYGWIN*) echo "Run the Windows PowerShell script instead: $SCRIPT_DIR/setup/install_windows.ps1" ;;
    *)          echo "Unsupported OS: $OS" ;;
esac
