#!/usr/bin/env bash

set -euo pipefail

INSTALL_CPPDBG="${INSTALL_CPPDBG:-1}"

if [[ "$INSTALL_CPPDBG" != "1" ]]; then
    echo "Skipping VS Code C++ debug adapter installation."
    exit 0
fi

install_with_cli() {
    local cli_name="$1"

    if ! command -v "$cli_name" >/dev/null 2>&1; then
        return 1
    fi

    echo "Installing ms-vscode.cpptools via $cli_name..."
    "$cli_name" --install-extension ms-vscode.cpptools --force
    return 0
}

if install_with_cli code; then
    exit 0
fi

if install_with_cli code-insiders; then
    exit 0
fi

echo "VS Code CLI not found. Skipping ms-vscode.cpptools install; OpenDebugAD7 will stay unavailable until VS Code is installed and the extension is added."
