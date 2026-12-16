local map = vim.keymap.set

-- j/k move by screen line when text wraps, unless given a count
map("n", "j", "v:count == 0 ? 'gj' : 'j'", { expr = true })
map("n", "k", "v:count == 0 ? 'gk' : 'k'", { expr = true })

-- Esc clears search highlighting
map("n", "<Esc>", "<cmd>nohlsearch<CR>")
