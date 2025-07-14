# Neovim Keymap Cheat Sheet

## 🔍 Telescope Navigation
| Keybind         | Action                             |
|-----------------|-------------------------------------|
| <leader>ff      | Find files                          |
| <leader>fg      | Live grep                           |
| v + <leader>fg  | Grep visual selection (regex)       |
| <leader>fb      | List open buffers                   |
| <leader>fh      | Find help tags                      |

## 🗂️ File & Tab Management
| Keybind         | Action                             |
|-----------------|-------------------------------------|
| <leader>sb      | Toggle file explorer (NvimTree)     |
| <leader>tn      | New tab                             |
| <leader>tc      | Close current tab                   |
| <leader>tp      | Previous tab                        |
| <leader>tf      | Next tab                            |
| <leader>b       | Switch to alternate buffer          |

## 🪟 Window & Split Navigation
| Keybind         | Action                             |
|-----------------|-------------------------------------|
| sh, sj, sk, sl  | Move between splits                 |
| <C-Up/Down>     | Resize horizontal split             |
| <C-Left/Right>  | Resize vertical split               |

## 🧠 Session Management
| Keybind         | Action                             |
|-----------------|-------------------------------------|
| <leader>rs      | Restore current session             |
| <leader>rl      | Restore last session                |

## 🔁 Header/Source Swap
| Keybind         | Action                             |
|-----------------|-------------------------------------|
| <leader>sf      | Swap between .cpp and .h            |

## 📋 Clipboard Integration
| Mode    | Keybind     | Action                                |
|---------|-------------|----------------------------------------|
| Normal  | <leader>y   | Yank selection to clipboard            |
| Visual  | <leader>y   | Yank to clipboard                      |
| Normal  | <leader>Y   | Yank entire line                       |
| Normal  | <leader>p   | Paste after cursor                     |
| Normal  | <leader>P   | Paste before cursor                    |
| Visual  | <leader>p   | Paste from clipboard (preserve)        |

## 🧭 LSP Navigation
| Keybind         | Action                             |
|-----------------|-------------------------------------|
| gd              | Go to definition                    |
| gD              | Go to declaration                   |
| gi              | Go to implementation                |
| gr              | List references                     |
| gb              | Jump back (<C-o>)                   |
| gf              | Jump forward (<C-i>)                |

## 🔁 Reloading
| Keybind         | Action                             |
|-----------------|-------------------------------------|
| <leader>rc      | Reload Neovim config                |

## 🐞 Debugging with nvim-dap
| Keybind         | Action                                |
|-----------------|----------------------------------------|
| <leader>dc      | Continue                              |
| <leader>db      | Toggle breakpoint                     |
| <leader>ds      | Step over                             |
| <leader>di      | Step into                             |
| <leader>do      | Step out                              |
| <leader>dt      | Run GTest under cursor                |
| <leader>du      | Toggle DAP UI                         |
| <leader>dq      | Terminate debug session + close UI    |

## 🖥️ Terminal
| Mode     | Keybind     | Action                         |
|----------|-------------|--------------------------------|
| Normal   | <leader>tt  | Toggle terminal                |
| Terminal | <Esc>       | Exit terminal mode             |

