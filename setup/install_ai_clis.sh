#!/usr/bin/env bash

set -euo pipefail

INSTALL_CODEX="${INSTALL_CODEX:-1}"
INSTALL_OPENCODE="${INSTALL_OPENCODE:-1}"
NPM_PREFIX="${NPM_PREFIX:-$HOME/.local}"
FORCE_INSTALL_CODEX="${FORCE_INSTALL_CODEX:-0}"
FORCE_INSTALL_OPENCODE="${FORCE_INSTALL_OPENCODE:-0}"
MIN_CODEX_VERSION="${MIN_CODEX_VERSION:-latest}"
MIN_OPENCODE_VERSION="${MIN_OPENCODE_VERSION:-latest}"

if [[ "$INSTALL_CODEX" != "1" && "$INSTALL_OPENCODE" != "1" ]]; then
    echo "Skipping Codex/OpenCode CLI installation."
    exit 0
fi

if ! command -v npm >/dev/null 2>&1; then
    echo "npm is required to install Codex/OpenCode CLIs." >&2
    exit 1
fi

extract_semver() {
    printf '%s\n' "$1" | grep -Eo '[0-9]+\.[0-9]+\.[0-9]+' | head -n 1 || true
}

version_lt() {
    local lhs="$1"
    local rhs="$2"
    [[ "$lhs" != "$rhs" ]] && [[ "$(printf '%s\n%s\n' "$lhs" "$rhs" | sort -V | head -n 1)" == "$lhs" ]]
}

resolve_target_version() {
    local package_name="$1"
    local requested_version="$2"

    if [[ -z "$requested_version" ]]; then
        printf '\n'
        return
    fi

    if [[ "$requested_version" == "latest" ]]; then
        npm view "$package_name" version
        return
    fi

    printf '%s\n' "$requested_version"
}

maybe_install_cli() {
    local bin_name="$1"
    local package_name="$2"
    local force_install="$3"
    local requested_min="$4"
    local target_version
    local installed_output=""
    local installed_version=""

    target_version="$(resolve_target_version "$package_name" "$requested_min")"

    if command -v "$bin_name" >/dev/null 2>&1; then
        installed_output="$("$bin_name" --version 2>/dev/null || true)"
        installed_version="$(extract_semver "$installed_output")"

        if [[ "$force_install" != "1" ]]; then
            if [[ -z "$target_version" ]]; then
                echo "$bin_name already exists at $(command -v "$bin_name"). Skipping install."
                return
            fi

            if [[ -n "$installed_version" ]] && ! version_lt "$installed_version" "$target_version"; then
                echo "$bin_name $installed_version already satisfies required version $target_version. Skipping install."
                return
            fi

            if [[ -z "$installed_version" ]]; then
                echo "$bin_name exists at $(command -v "$bin_name"), but version could not be parsed. Skipping install."
                return
            fi

            echo "$bin_name $installed_version is below required version $target_version. Upgrading."
        fi
    fi

    if [[ -n "$target_version" ]]; then
        echo "Installing $bin_name from $package_name@$target_version to $NPM_PREFIX..."
        npm install -g --prefix "$NPM_PREFIX" "$package_name@$target_version"
    else
        echo "Installing $bin_name from $package_name to $NPM_PREFIX..."
        npm install -g --prefix "$NPM_PREFIX" "$package_name"
    fi
}

mkdir -p "$NPM_PREFIX/bin" "$NPM_PREFIX/lib"

if [[ "$INSTALL_CODEX" == "1" ]]; then
    maybe_install_cli "codex" "@openai/codex" "$FORCE_INSTALL_CODEX" "$MIN_CODEX_VERSION"
fi

if [[ "$INSTALL_OPENCODE" == "1" ]]; then
    maybe_install_cli "opencode" "opencode-ai" "$FORCE_INSTALL_OPENCODE" "$MIN_OPENCODE_VERSION"
fi

echo "AI CLI install complete."
