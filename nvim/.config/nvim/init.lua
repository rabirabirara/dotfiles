-- Neovim configuration
require("config.lazy")

-- Built-in colorscheme
vim.cmd.colorscheme("darkblue")

-- Shift+Tab exits insert mode (same as <Esc>)
vim.keymap.set('i', '<S-Tab>', '<Esc>', { desc = 'Exit insert mode' })
