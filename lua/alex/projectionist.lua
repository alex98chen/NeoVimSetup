vim.g.projectionist_heuristics = {
    ["*.h"] = {
        alternate = { "{}.cpp", "{}.cc", "{}.c" },
        type = "header",
    },
    ["*.cpp"] = {
        alternate = "{}.h",
        type = "source",
    },
    ["*.cc"] = {
        alternate = "{}.h",
        type = "source",
    },
    ["*.c"] = {
        alternate = "{}.h",
        type = "source",
    },
}
