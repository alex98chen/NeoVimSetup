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
    local function guess_gtest_binary()
        local project_root = vim.fn.getcwd()
        local filename = vim.fn.expand("%:t:r")

        -- Recursively search build/ for an executable with the same name
        local handle = io.popen(
            "find "
                .. project_root
                .. "/build -type f -executable -name '"
                .. filename
                .. "' 2>/dev/null"
        )
        local result = handle:read("*a")
        handle:close()

        local match = result:match("[^\r\n]+")
        if match then
            return match
        else
            print("No matching binary found. Please enter manually.")
            return vim.fn.input(
                "Path to GTest binary: ",
                project_root .. "/build/",
                "file"
            )
        end
    end

    local binary = guess_gtest_binary()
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
