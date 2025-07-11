local dap = require("dap")
local M = {}

function M.detect_gtest_name_under_cursor()
    local line = vim.api.nvim_get_current_line()
    local patterns = {
        "TEST[_F]*%(([%w_]+),%s*([%w_]+)%)",
    }
    for _, pattern in ipairs(patterns) do
        local suite, case = line:match(pattern)
        if suite and case then
            return suite .. "." .. case
        end
    end
    return nil
end

function M.run_gtest_prompt()
    local binary = vim.fn.input(
        "Path to GTest binary: ",
        vim.fn.getcwd() .. "/",
        "file"
    )
    local test_name = M.detect_gtest_name_under_cursor()
        or vim.fn.input("Test name (e.g. MySuite.MyCase): ")

    require("dapui").open()

    dap.run({
        name = "Run GTest",
        type = "cppdbg",
        request = "launch",
        program = binary,
        args = { "--gtest_filter=" .. test_name },
        cwd = vim.fn.getcwd(),
        stopAtEntry = false,
        setupCommands = {
            {
                text = "-enable-pretty-printing",
                description = "Enable GDB pretty printing",
                ignoreFailures = true,
            },
        },
    })
end

return M
