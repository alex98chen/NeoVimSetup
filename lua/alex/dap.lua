local dap = require("dap")

----------------------------------------------------------------------
-- Adapter: cppdbg (GDB)
----------------------------------------------------------------------

local matches = vim.fn.glob(
    vim.fn.expand("~/.vscode/extensions/ms-vscode.cpptools-*/debugAdapters/bin/OpenDebugAD7"),
    false,
    true
)

if #matches == 0 then
    vim.notify(
        "OpenDebugAD7 not found in ~/.vscode/extensions; C/C++ DAP is disabled",
        vim.log.levels.WARN
    )
else
    table.sort(matches)
    local cppdbg_path = matches[#matches]

    dap.adapters.cppdbg = {
        id = "cppdbg",
        type = "executable",
        command = cppdbg_path,
    }
end

----------------------------------------------------------------------
-- Helper: pick only ROS 2 node processes
-- Filters to processes containing "--ros-args"
-- Excludes ros2 CLI, ros2 bag, launch processes, etc.
----------------------------------------------------------------------

local function pick_ros_node_pid()
    local cmd = table.concat({
        "ps -eo pid=,args= | ",
        "grep -- '--ros-args' | ",
        "grep -v ' /opt/ros/.*/bin/ros2 ' | ",
        "grep -v 'ros2 bag ' | ",
        "grep -v 'ros2 launch ' | ",
        "grep -v 'grep '",
    })

    local lines = vim.fn.systemlist(cmd)
    if #lines == 0 then
        vim.notify("No ROS node processes found.", vim.log.levels.WARN)
        return nil
    end

    return coroutine.create(function(co)
        vim.ui.select(
            lines,
            { prompt = "Select ROS 2 node process:" },
            function(choice)
                if not choice then
                    coroutine.resume(co, nil)
                    return
                end
                local pid = choice:match("^%s*(%d+)")
                coroutine.resume(co, tonumber(pid))
            end
        )
    end)
end

----------------------------------------------------------------------
-- Configurations
----------------------------------------------------------------------

dap.configurations.cpp = {
    --------------------------------------------------------------------
    -- Launch GTest binary
    --------------------------------------------------------------------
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
        MIMode = "gdb",
        setupCommands = {
            {
                description = "Enable pretty-printing for gdb",
                text = "-enable-pretty-printing",
                ignoreFailures = true,
            },
        },
    },

    --------------------------------------------------------------------
    -- Attach to running ROS 2 node (filtered picker)
    --------------------------------------------------------------------
    {
        name = "Attach (ROS nodes only)",
        type = "cppdbg",
        request = "attach",
        processId = pick_ros_node_pid,

        -- REQUIRED for cppdbg attach
        program = function()
            return vim.fn.input(
                "Path to node executable (install/.../lib/...): ",
                vim.fn.getcwd() .. "/install/",
                "file"
            )
        end,

        MIMode = "gdb",
        setupCommands = {
            {
                description = "Enable pretty-printing for gdb",
                text = "-enable-pretty-printing",
                ignoreFailures = true,
            },
        },
    },
}

-- Optional: reuse for C files
dap.configurations.c = dap.configurations.cpp
