local function check_exec(name, label)
    if vim.fn.executable(name) == 0 then
        vim.schedule(function()
            vim.notify(
                string.format(
                    "Missing dependency: '%s' (%s)",
                    name,
                    label or name
                ),
                vim.log.levels.WARN
            )
        end)
    end
end

local function check_neovim_version()
    if vim.fn.has("nvim-0.10") == 0 then
        local version = vim.version()
        local current = string.format("%d.%d.%d", version.major, version.minor, version.patch)
        vim.schedule(function()
            vim.notify(
                string.format(
                    "Neovim %s detected: LSP support is disabled until Neovim 0.10+ is installed",
                    current
                ),
                vim.log.levels.WARN
            )
        end)
    end
end

check_neovim_version()
check_exec("rg", "ripgrep (required for Telescope live_grep)")
check_exec("clangd", "C++ LSP backend (for Find Usages)")
check_exec("cmake", "C++ build system (needed for compile_commands.json)")
check_exec("git", "required for plugin downloads")
check_exec("tmux", "terminal multiplexer (used by nvim-workspace)")
check_exec("codex", "OpenAI Codex CLI (optional assistant pane)")
check_exec("opencode", "OpenCode CLI (optional assistant pane)")
