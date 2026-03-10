vim.g.mapleader = " "
require("alex.check_dependencies")
require("alex.options")
require("alex.lazy")
require("alex.projectionist")
require("alex.dap_helpers")
require("alex.keymaps")

-- Color scheme
vim.cmd.colorscheme("nightfox")
vim.cmd([[
  hi Normal guibg=NONE ctermbg=NONE
  hi NormalNC guibg=NONE ctermbg=NONE
  hi SignColumn guibg=NONE ctermbg=NONE
  hi StatusLine guibg=NONE ctermbg=NONE
  hi Pmenu guibg=NONE ctermbg=NONE
]])

vim.cmd([[
  hi NvimTreeNormal guibg=NONE ctermbg=NONE
  hi NvimTreeNormalNC guibg=NONE ctermbg=NONE
  hi NvimTreeEndOfBuffer guibg=NONE ctermbg=NONE
  hi TermNormal guibg=NONE ctermbg=NONE
  hi TermNormalNC guibg=NONE ctermbg=NONE
  hi Terminal guibg=NONE ctermbg=NONE
  hi NormalFloat guibg=NONE ctermbg=NONE
  hi FloatBorder guibg=NONE ctermbg=NONE
]])

-- Format lua files
vim.api.nvim_create_autocmd("BufWritePre", {
    pattern = "*.lua",
    callback = function()
        local filepath = vim.fn.expand("%:p")
        vim.cmd("silent! write") -- save first to disk
        vim.fn.system({ "/usr/local/bin/stylua", filepath })
        vim.cmd("edit!") -- reload the file to reflect formatting changes
    end,
})

vim.opt.wildignore:append({
    "**/build/**",
    "**/install/**",
    "**/dist/**",
    "**/.git/**",
})

-- Refresh on changes
vim.api.nvim_create_autocmd({ "FocusGained", "BufEnter" }, {
  pattern = "*",
  command = "checktime",
})


vim.api.nvim_create_user_command("Cheatsheet", function()
    vim.cmd("tabnew ~/.config/nvim/nvim_keymap_cheatsheet.md")
end, { desc = "Open Neovim Keymap Cheatsheet" })
