#!/usr/bin/env bash

set -euo pipefail

usage() {
    cat <<'EOF'
Usage: nvim_tmux_workspace.sh [path] [--assistant codex|opencode|auto] [--assistant-dir DIR] [--layout bottom|right] [--size N] [--session NAME] [--project-assistant]

Creates a tmux workspace with Neovim in the main pane and an assistant CLI
(`codex` or `opencode`) in a second pane. Neovim opens in the requested
workspace path, while the assistant pane defaults to this NeoVimSetup repo.
With --project-assistant, the assistant side is split into two panes:
top pane for the opened project/workspace directory, bottom pane for this repo.

Examples:
  nvim_tmux_workspace.sh
  nvim_tmux_workspace.sh ~/src/project --assistant codex
  nvim_tmux_workspace.sh . --assistant-dir ~/notes/neovim-help
  nvim_tmux_workspace.sh . --layout right --size 20
  nvim_tmux_workspace.sh . --project-assistant
EOF
}

require_cmd() {
    if ! command -v "$1" >/dev/null 2>&1; then
        printf 'Missing required command: %s\n' "$1" >&2
        exit 1
    fi
}

pick_assistant() {
    local requested="$1"

    if [[ "$requested" != "auto" ]]; then
        if command -v "$requested" >/dev/null 2>&1; then
            printf '%s\n' "$requested"
            return
        fi
        printf 'Assistant command not found: %s\n' "$requested" >&2
        exit 1
    fi

    if command -v codex >/dev/null 2>&1; then
        printf 'codex\n'
        return
    fi

    if command -v opencode >/dev/null 2>&1; then
        printf 'opencode\n'
        return
    fi

    printf 'Neither codex nor opencode is installed.\n' >&2
    exit 1
}

path_arg="."
assistant="auto"
layout="right"
size="20"
session_name=""
project_assistant="0"
script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" 2>/dev/null && pwd)"
default_assistant_dir="$(cd "$script_dir/.." 2>/dev/null && pwd)"
assistant_dir="$default_assistant_dir"

while [[ $# -gt 0 ]]; do
    case "$1" in
        --assistant)
            assistant="${2:-}"
            shift 2
            ;;
        --assistant-dir)
            assistant_dir="${2:-}"
            shift 2
            ;;
        --layout)
            layout="${2:-}"
            shift 2
            ;;
        --size)
            size="${2:-}"
            shift 2
            ;;
        --session)
            session_name="${2:-}"
            shift 2
            ;;
        --project-assistant)
            project_assistant="1"
            shift
            ;;
        -h|--help)
            usage
            exit 0
            ;;
        -*)
            printf 'Unknown option: %s\n' "$1" >&2
            usage >&2
            exit 1
            ;;
        *)
            path_arg="$1"
            shift
            ;;
    esac
done

require_cmd tmux
require_cmd nvim

case "$layout" in
    bottom|right) ;;
    *)
        printf 'Invalid layout: %s\n' "$layout" >&2
        exit 1
        ;;
esac

if ! [[ "$size" =~ ^[0-9]+$ ]]; then
    printf 'Size must be a positive integer: %s\n' "$size" >&2
    exit 1
fi

resolved_path="$(cd "$(dirname "$path_arg")" 2>/dev/null && pwd)/$(basename "$path_arg")"

if [[ -d "$path_arg" ]]; then
    workspace_dir="$(cd "$path_arg" 2>/dev/null && pwd)"
    nvim_target_cmd="nvim '+NvimTreeOpen' '+wincmd p'"
elif [[ -f "$path_arg" ]]; then
    workspace_dir="$(cd "$(dirname "$path_arg")" 2>/dev/null && pwd)"
    nvim_target_cmd="nvim $(printf '%q' "$resolved_path") '+NvimTreeOpen' '+wincmd p'"
else
    printf 'Path does not exist: %s\n' "$path_arg" >&2
    exit 1
fi

if [[ ! -d "$assistant_dir" ]]; then
    printf 'Assistant directory does not exist: %s\n' "$assistant_dir" >&2
    exit 1
fi

assistant_dir="$(cd "$assistant_dir" 2>/dev/null && pwd)"
assistant_cmd="$(pick_assistant "$assistant")"

if [[ -z "$session_name" ]]; then
    session_name="nvim-$(basename "$workspace_dir" | tr -cs '[:alnum:]' '-')"
fi

split_flag="-v"
if [[ "$layout" == "right" ]]; then
    split_flag="-h"
fi

assistant_exec_cmd="$assistant_cmd"
if [[ "$assistant_cmd" == "codex" ]]; then
    assistant_exec_cmd="codex --no-alt-screen"
fi

assistant_shell_cmd="cd $(printf '%q' "$assistant_dir") && exec $assistant_exec_cmd"
project_assistant_shell_cmd="cd $(printf '%q' "$workspace_dir") && exec $assistant_exec_cmd"
nvim_shell_cmd="cd $(printf '%q' "$workspace_dir") && exec $nvim_target_cmd"
split_size="${size}%"

create_assistant_layout() {
    local target="$1"
    local assistant_pane

    assistant_pane="$(tmux split-window -P -F '#{pane_id}' "$split_flag" -t "$target" -l "$split_size" -c "$assistant_dir" "$assistant_shell_cmd")"

    if [[ "$project_assistant" == "1" ]]; then
        tmux split-window -v -t "$assistant_pane" -l 50% -c "$workspace_dir" "$project_assistant_shell_cmd"
    fi
}

if [[ -n "${TMUX:-}" ]]; then
    tmux new-window -n "$session_name" -c "$workspace_dir"
    tmux send-keys -t "$session_name" "$nvim_shell_cmd" C-m
    create_assistant_layout "$session_name"
    tmux select-pane -t "$session_name:.1"
    exit 0
fi

if tmux has-session -t "$session_name" 2>/dev/null; then
    exec tmux attach-session -t "$session_name"
fi

tmux new-session -d -s "$session_name" -c "$workspace_dir" "$nvim_shell_cmd"
create_assistant_layout "$session_name"
tmux select-pane -t "$session_name:.1"
exec tmux attach-session -t "$session_name"
