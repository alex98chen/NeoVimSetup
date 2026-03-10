#!/usr/bin/env bash

set -euo pipefail

if [[ -z "${TMUX:-}" ]]; then
    printf 'Not running inside tmux.\n' >&2
    exit 1
fi

tmux resize-pane -Z
