#!/usr/bin/env bash

set -euo pipefail

LOCAL_BIN_EXPORT='export PATH="$HOME/.local/bin:$PATH"'
MANAGED_BLOCK_START='# Added by NeoVimSetup'
MANAGED_BLOCK_END='# End NeoVimSetup'

append_path_block_if_missing() {
    local target_file="$1"

    touch "$target_file"

    if grep -Fq "$LOCAL_BIN_EXPORT" "$target_file"; then
        return
    fi

    {
        printf '\n%s\n' "$MANAGED_BLOCK_START"
        printf '%s\n' "$LOCAL_BIN_EXPORT"
        printf '%s\n' "$MANAGED_BLOCK_END"
    } >> "$target_file"
}

append_path_block_if_missing "$HOME/.profile"
append_path_block_if_missing "$HOME/.bashrc"
append_path_block_if_missing "$HOME/.zshrc"
