local dap = require("dap")

dap.adapters.cppdbg = {
    id = "cppdbg",
    type = "executable",
    command = "/home/alexchen/.vscode/extensions/ms-vscode.cpptools-1.26.3-linux-x64/debugAdapters/bin/OpenDebugAD7",
}

dap.configurations.cpp = {
    {
        name = "Launch GTest Binary",
        type = "cppdbg",
        request = "launch",
        program = function()
            return vim.fn.input(
                "Path to gtest binary: ",
                vim.fn.getcwd() .. "/",
                "file"
            )
        end,
        cwd = "${workspaceFolder}",
        stopAtEntry = false,
        args = function()
            return vim.split(vim.fn.input("GTest args: "), " ")
        end,
        setupCommands = {
            {
                description = "Enable pretty-printing for gdb",
                text = "-enable-pretty-printing",
                ignoreFailures = true,
            },
        },
    },
}
