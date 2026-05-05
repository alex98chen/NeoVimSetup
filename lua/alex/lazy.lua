local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.loop.fs_stat(lazypath) then
    vim.fn.system({
        "git",
        "clone",
        "--filter=blob:none",
        "https://github.com/folke/lazy.nvim.git",
        "--branch=stable",
        lazypath,
    })
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup({ -- your plugins here
    { "nvim-treesitter/nvim-treesitter", build = ":TSUpdate" },
    { "nvim-lualine/lualine.nvim" },
    {
        "folke/which-key.nvim",
        event = "VeryLazy",
        opts = {
            delay = 0,
            spec = {
                { "<leader>f", group = "Find" },
                { "<leader>g", group = "Git" },
                { "<leader>t", group = "Tabs/Terminal" },
                { "<leader>r", group = "Restore/Reload" },
                { "<leader>d", group = "Debug" },
                { "<leader>s", group = "Splits/Sidebar" },
                { "<leader>q", group = "Session" },
            },
        },
        config = function(_, opts)
            local wk = require("which-key")
            wk.setup(opts)
            wk.add(opts.spec)
        end,
    },
    {
        "nvim-telescope/telescope.nvim",
        dependencies = {
            "nvim-lua/plenary.nvim",
            "nvim-telescope/telescope-project.nvim",
        },
    },
    {
        "lewis6991/gitsigns.nvim",
        config = function()
            require("gitsigns").setup({
                signs = {
                    add = { text = "+" },
                    change = { text = "~" },
                    delete = { text = "_" },
                    topdelete = { text = "^" },
                    changedelete = { text = "~" },
                },
                current_line_blame = false,
            })
        end,
    },
    {
        "sindrets/diffview.nvim",
        dependencies = {
            "nvim-lua/plenary.nvim",
        },
    },
    {
        "folke/tokyonight.nvim",
        lazy = false,
        priority = 1000,
        opts = { transparent = true },
    },
    {
        "EdenEast/nightfox.nvim",
        lazy = false,
        priority = 1000,
        options = { transparent = true },
    },

    {
        "neovim/nvim-lspconfig",
        enabled = vim.fn.has("nvim-0.10") == 1,
        config = function()
            vim.lsp.config("clangd", {
                on_init = function(client)
                    -- Filter out workspace folders containing /install/
                    local folders = client.workspace_folders or {}
                    client.workspace_folders = vim.tbl_filter(
                        function(folder)
                            return not folder.name:match("/install/")
                        end,
                        folders
                    )
                end,
            })
            vim.lsp.enable("clangd")

            vim.lsp.config("cmake", {})
            vim.lsp.enable("cmake")
        end,
    },
    -- Sidebar with tree
    {
        "nvim-tree/nvim-tree.lua",
        dependencies = { "nvim-tree/nvim-web-devicons" },
        config = function()
            local function my_on_attach(bufnr)
                local api = require("nvim-tree.api")

                local opts = function(desc)
                    return {
                        desc = "nvim-tree: " .. desc,
                        buffer = bufnr,
                        noremap = true,
                        silent = true,
                        nowait = true,
                    }
                end

                -- Default mappings
                api.config.mappings.default_on_attach(bufnr)

                -- Custom mappings
                vim.keymap.set(
                    "n",
                    "v",
                    api.node.open.vertical,
                    opts("Open: Vertical Split")
                )
                vim.keymap.set(
                    "n",
                    "h",
                    api.node.open.horizontal,
                    opts("Open: Horizontal Split")
                )
                vim.keymap.set(
                    "n",
                    "t",
                    api.node.open.tab,
                    opts("Open: New Tab")
                )
            end

            require("nvim-tree").setup({
                on_attach = my_on_attach,
                view = {
                    width = 30,
                    relativenumber = true,
                },
                renderer = {
                    group_empty = true,
                },
                filters = {
                    dotfiles = false,
                },
            })
        end,
    },
    -- bottom terminal
    {
        "akinsho/toggleterm.nvim",
        version = "*",
        config = function()
            require("toggleterm").setup({
                direction = "horizontal", -- Bottom panel
                size = 15, -- Height of terminal
                open_mapping = [[<C-t>]], -- Key to toggle
                shade_terminals = true,
                insert_mappings = true,
                terminal_mappings = true,
            })
        end,
    },
    {
        "folke/persistence.nvim",
        event = "BufReadPre", -- or "VimEnter"
        opts = {
            options = { "buffers", "curdir", "tabpages", "winsize" }, -- what to save
        },
        keys = {
            {
                "<leader>qs",
                function()
                    require("persistence").load()
                end,
                desc = "Restore session",
            },
            {
                "<leader>ql",
                function()
                    require("persistence").load({ last = true })
                end,
                desc = "Restore last session",
            },
            {
                "<leader>qd",
                function()
                    require("persistence").stop()
                end,
                desc = "Don't save session",
            },
        },
    },
    {
        "hrsh7th/nvim-cmp",
        dependencies = {
            "hrsh7th/cmp-nvim-lsp",
            "hrsh7th/cmp-buffer",
            "hrsh7th/cmp-path",
            "hrsh7th/cmp-cmdline",
            "L3MON4D3/LuaSnip",
            "saadparwaiz1/cmp_luasnip",
        },
        config = function()
            local cmp = require("cmp")
            local luasnip = require("luasnip")

            cmp.setup({
                snippet = {
                    expand = function(args)
                        luasnip.lsp_expand(args.body)
                    end,
                },
                mapping = cmp.mapping.preset.insert({
                    ["<Tab>"] = cmp.mapping(function(fallback)
                        if cmp.visible() then
                            cmp.select_next_item()
                        elseif luasnip.expand_or_jumpable() then
                            luasnip.expand_or_jump()
                        else
                            fallback()
                        end
                    end, { "i", "s" }),

                    ["<S-Tab>"] = cmp.mapping(function(fallback)
                        if cmp.visible() then
                            cmp.select_prev_item()
                        elseif luasnip.jumpable(-1) then
                            luasnip.jump(-1)
                        else
                            fallback()
                        end
                    end, { "i", "s" }),

                    ["<CR>"] = cmp.mapping.confirm({ select = true }),
                }),
                sources = cmp.config.sources({
                    { name = "nvim_lsp" },
                    { name = "luasnip" },
                    { name = "buffer" },
                    { name = "path" },
                }),
            })
        end,
    },
    -- For file switching
    { "tpope/vim-projectionist" },
    -- debugging
    {
        "mfussenegger/nvim-dap",
        dependencies = {
            "rcarriga/nvim-dap-ui",
            "theHamsta/nvim-dap-virtual-text", -- optional, shows variable values inline
            "nvim-neotest/nvim-nio",
        },
        config = function()
            require("alex.dap")
            local dapui_ok, dapui = pcall(require, "dapui")
            if dapui_ok then
                dapui.setup()
            else
                vim.notify("nvim-dap-ui is unavailable; debug UI is disabled", vim.log.levels.WARN)
            end

            local virtual_text_ok, virtual_text = pcall(require, "nvim-dap-virtual-text")
            if virtual_text_ok then
                virtual_text.setup()
            else
                vim.notify(
                    "nvim-dap-virtual-text is unavailable; inline debug text is disabled",
                    vim.log.levels.WARN
                )
            end
        end,
    },
})
