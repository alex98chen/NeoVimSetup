local builtin = require("telescope.builtin")

local function move_to_direction(direction)
    local current_win = vim.api.nvim_get_current_win()
    vim.cmd("wincmd " .. direction)

    if vim.api.nvim_get_current_win() ~= current_win then
        return
    end

    if not vim.env.TMUX then
        return
    end

    local tmux_direction = ({
        h = "L",
        j = "D",
        k = "U",
        l = "R",
    })[direction]

    if tmux_direction then
        vim.fn.system({ "tmux", "select-pane", "-" .. tmux_direction })
    end
end

vim.keymap.set(
    "n",
    "<leader>ff",
    builtin.find_files,
    { desc = "Find Files" }
)
vim.keymap.set(
    "n",
    "<leader>fg",
    builtin.live_grep,
    { desc = "Live Grep" }
)

vim.keymap.set("v", "<leader>fg", function()
    vim.cmd('normal! "vy')
    local text = vim.fn.getreg("v")

    -- Escape regex metacharacters (keep _)
    text = text:gsub("([^%w_])", "\\%1")

    -- Match exact prefix followed by non-word character or end of word
    local pattern = text .. [[(?:\W|$)]]

    require("telescope.builtin").grep_string({
        search = pattern,
        use_regex = true,
    })
end, {
    noremap = true,
    silent = true,
    desc = "Grep Visual Selection (regex)",
})

vim.keymap.set(
    "n",
    "<leader>fb",
    builtin.buffers,
    { desc = "Find Buffers" }
)
vim.keymap.set(
    "n",
    "<leader>fh",
    builtin.help_tags,
    { desc = "Help Tags" }
)
vim.keymap.set("n", "<leader>gv", "<cmd>DiffviewOpen<CR>", { desc = "Open Git Diff View" })
vim.keymap.set(
    "n",
    "<leader>gh",
    "<cmd>DiffviewFileHistory %<CR>",
    { desc = "File Git History" }
)
vim.keymap.set("n", "<leader>gq", "<cmd>DiffviewClose<CR>", { desc = "Close Git Diff View" })
vim.keymap.set("n", "<leader>gn", function()
    require("gitsigns").next_hunk()
end, { desc = "Next Git Hunk" })
vim.keymap.set("n", "<leader>gp", function()
    require("gitsigns").prev_hunk()
end, { desc = "Previous Git Hunk" })
vim.keymap.set("n", "<leader>gb", function()
    require("gitsigns").preview_hunk()
end, { desc = "Preview Git Hunk" })
-- nvim-tree bindings
vim.keymap.set(
    "n",
    "<leader>sb",
    ":NvimTreeToggle<CR>",
    { desc = "Toggle File Explorer" }
)
vim.keymap.set("n", "<leader>tn", ":tabnew<CR>", { desc = "New Tab" })
vim.keymap.set("n", "<leader>tc", ":tabclose<CR>", { desc = "Close Tab" })
vim.keymap.set(
    "n",
    "<leader>tp",
    ":tabprevious<CR>",
    { desc = "Previous Tab" }
)
vim.keymap.set("n", "<leader>tf", ":tabnext<CR>", { desc = "Next Tab" })

-- End of nvim-tree bindings
-- Terminal bindings
vim.keymap.set(
    "n",
    "<leader>tt",
    "<cmd>ToggleTerm<CR>",
    { desc = "Toggle Terminal" }
)
vim.keymap.set("n", "<leader>tz", function()
    if vim.env.TMUX then
        vim.fn.system({ "tmux", "resize-pane", "-Z" })
    else
        vim.notify("Tmux session not detected", vim.log.levels.WARN)
    end
end, { desc = "Toggle Assistant Pane" })
vim.keymap.set(
    "t",
    "<Esc>",
    [[<C-\><C-n>]],
    { desc = "Exit terminal mode" }
)
-- End of terminal bindings
-- -- Session Management (using persistence.nvim)
vim.keymap.set("n", "<leader>rs", function()
    require("persistence").load()
end, { noremap = true, silent = true, desc = "Restore Current Session" })

vim.keymap.set("n", "<leader>rl", function()
    require("persistence").load({ last = true })
end, { noremap = true, silent = true, desc = "Restore Last Session" })
-- End of session management
--
-- Resize splits with Ctrl + arrow keys
vim.keymap.set("n", "<C-Up>", ":resize -2<CR>", { silent = true, desc = "Resize split up" })
vim.keymap.set("n", "<C-Down>", ":resize +2<CR>", { silent = true, desc = "Resize split down" })
vim.keymap.set(
    "n",
    "<C-Left>",
    ":vertical resize -2<CR>",
    { silent = true, desc = "Resize split left" }
)
vim.keymap.set(
    "n",
    "<C-Right>",
    ":vertical resize +2<CR>",
    { silent = true, desc = "Resize split right" }
)
-- Navigation
-- Instead of <C-w>h/j/k/l to move, use sh/sj/sk/sl
vim.keymap.set("n", "sh", "<C-w>h", { desc = "Move to left split" })
vim.keymap.set("n", "sj", "<C-w>j", { desc = "Move to lower split" })
vim.keymap.set("n", "sk", "<C-w>k", { desc = "Move to upper split" })
vim.keymap.set("n", "sl", "<C-w>l", { desc = "Move to right split" })
vim.keymap.set("n", "<leader>sh", function()
    move_to_direction("h")
end, { desc = "Move left across Neovim/Tmux" })
vim.keymap.set("n", "<leader>sj", function()
    move_to_direction("j")
end, { desc = "Move down across Neovim/Tmux" })
vim.keymap.set("n", "<leader>sk", function()
    move_to_direction("k")
end, { desc = "Move up across Neovim/Tmux" })
vim.keymap.set("n", "<leader>sl", function()
    move_to_direction("l")
end, { desc = "Move right across Neovim/Tmux" })
vim.keymap.set("n", "<leader>b", "<C-^>", { desc = "Previous buffer" })

--
--
-- Swap file
vim.keymap.set("n", "<leader>sf", function()
    local current = vim.fn.expand("%:p") -- full path
    local rel = nil
    local root = vim.fn.expand("%:p:h")
    local target = nil
    local alt_path = nil

    -- Walk up to find project root
    while root ~= "/" do
        local entries = vim.fn.readdir(root)
        local has_src = vim.tbl_contains(entries, "src")
        local has_include = vim.tbl_contains(entries, "include")
        if has_src or has_include then
            break
        end
        root = vim.fn.fnamemodify(root, ":h")
    end

    if not root or root == "/" then
        print("Not in src/ or include/ directory")
        return
    end

    rel = current:sub(#root + 2)

    local function try_extensions(base, exts)
        for _, ext in ipairs(exts) do
            local trial = base:gsub("%.%w+$", ext)
            if vim.fn.filereadable(trial) == 1 then
                return trial
            end
        end
        return nil
    end

    if rel:match("^include/") then
        target = rel:gsub("^include/", "src/")
        local base = root .. "/" .. target
        alt_path = try_extensions(base, { ".cpp", ".cc", ".c" })
    elseif rel:match("^src/") then
        target = rel:gsub("^src/", "include/")
        alt_path = root .. "/" .. target:gsub("%.%w+$", ".h")
    else
        print("File not in src/ or include/ structure")
        return
    end

    if alt_path and vim.fn.filereadable(alt_path) == 1 then
        vim.cmd("edit " .. alt_path)
    else
        print("Alternate file not found: " .. (alt_path or "nil"))
    end
end, { desc = "Swap .h/.cpp file" })

-- Copy to clipboard stuff
-- Normal mode: <leader>y to yank current line to system clipboard
vim.keymap.set("n", "<leader>y", '"+y', { desc = "Yank to clipboard" })

-- Visual mode: <leader>y to yank selection to system clipboard
vim.keymap.set("v", "<leader>y", '"+y', { desc = "Yank to clipboard" })

-- Normal mode: <leader>Y to yank entire line to clipboard (like yy)
vim.keymap.set(
    "n",
    "<leader>Y",
    '"+yy',
    { desc = "Yank line to clipboard" }
)

-- Normal mode: <leader>p to paste after cursor from clipboard
vim.keymap.set("n", "<leader>p", '"+p', { desc = "Paste from clipboard" })

-- Normal mode: <leader>P to paste before cursor from clipboard
vim.keymap.set(
    "n",
    "<leader>P",
    '"+P',
    { desc = "Paste before from clipboard" }
)

-- Visual mode: replace selection with clipboard (preserve clipboard)
vim.keymap.set(
    "v",
    "<leader>p",
    '"_d"+P',
    { desc = "Paste from clipboard (preserve)" }
)

-- lsp stuff
vim.keymap.set(
    "n",
    "gd",
    vim.lsp.buf.definition,
    { desc = "Go to Definition" }
)
vim.keymap.set(
    "n",
    "gD",
    vim.lsp.buf.declaration,
    { desc = "Go to Declaration" }
)
vim.keymap.set(
    "n",
    "gi",
    vim.lsp.buf.implementation,
    { desc = "Go to Implementation" }
)
vim.keymap.set(
    "n",
    "gr",
    vim.lsp.buf.references,
    { desc = "Find References" }
)

vim.keymap.set("n", "gb", "<C-o>", { desc = "Jump back" })
vim.keymap.set("n", "gf", "<C-i>", { desc = "Jump forward" })

-- Reload config
vim.keymap.set("n", "<leader>rc", function()
    dofile(vim.fn.stdpath("config") .. "/init.lua")
end, { desc = "Reload Config" })
vim.keymap.set("n", "<leader>rp", "<cmd>Lazy sync<CR>", { desc = "Sync Plugins" })

-- Debug
-- Debugging core actions
vim.keymap.set("n", "<leader>dc", function()
    require("dap").continue()
end, { desc = "DAP Continue" })
vim.keymap.set("n", "<leader>db", function()
    require("dap").toggle_breakpoint()
end, { desc = "DAP Toggle Breakpoint" })
vim.keymap.set("n", "<leader>ds", function()
    require("dap").step_over()
end, { desc = "DAP Step Over" })
vim.keymap.set("n", "<leader>di", function()
    require("dap").step_into()
end, { desc = "DAP Step Into" })
vim.keymap.set("n", "<leader>do", function()
    require("dap").step_out()
end, { desc = "DAP Step Out" })
vim.keymap.set("n", "<leader>dp", function()
  require("dap").pause()
end, { desc = "DAP Pause (interrupt)" })


-- GTest-specific
vim.keymap.set("n", "<leader>dt", function()
    require("alex.dap_helpers").run_gtest_prompt()
end, { desc = "Run GTest under cursor" })

-- UI and session control
vim.keymap.set("n", "<leader>du", function()
    require("dapui").toggle()
end, { desc = "Toggle DAP UI" })
vim.keymap.set("n", "<leader>dq", function()
    require("dap").terminate()
    require("dapui").close()
end, { desc = "Quit DAP & close UI" })

-- Explain issues
vim.keymap.set(
    "n",
    "<leader>e",
    vim.diagnostic.open_float,
    { desc = "Show Diagnostic Under Cursor" }
)

-- Map comma to act like @ so you can use ,a instead of @a
vim.keymap.set("n", ",", "@", { noremap = true, desc = "Run macro from register" })

-- Map ,, to repeat the last macro (like @@)
vim.keymap.set("n", ",,", "@@", { noremap = true, desc = "Repeat last macro" })
