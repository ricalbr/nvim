-- c++
vim.opt_local.tabstop = 4
vim.opt_local.softtabstop = 4
vim.opt_local.shiftwidth = 4
vim.opt_local.expandtab = true
vim.opt_local.fileformat = 'unix'
vim.opt_local.foldlevel = 99
vim.opt_local.foldlevelstart = 99
vim.opt_local.commentstring = '//%s' -- avoid /*%s*/ commstring

local opts = { noremap = true, silent = true, buffer = true }

-- make program (compile with sanitizers)
vim.opt_local.makeprg = 'g++ -std=c++17 -Wshadow -Wall -g -I include % -fsanitize=address -fsanitize=undefined -D_GLIBCXX_DEBUG -o %:r'
vim.keymap.set('n', '<F6>', '<cmd>make<CR>', opts)
vim.keymap.set('i', '<F6>', '<Esc><cmd>make<CR>', opts)

-- compile with -O2 flag (optimized)
vim.keymap.set('n', '<F7>', '<cmd>w <bar> !g++ -std=c++17 -Wshadow -Wall -O2 -Wno-unused-result -I include % -o %:r <CR>', opts)
vim.keymap.set('i', '<F7>', '<Esc><cmd>w <bar> !g++ -std=c++17 -Wshadow -Wall -O2 -Wno-unused-result -I include % -o %:r <CR>', opts)

-- execute
vim.keymap.set('n', '<F8>', '<cmd>!./%:r<CR>', opts)
vim.keymap.set('i', '<F8>', '<Esc><cmd>!./%:r<CR>', opts)

-- debugging
vim.keymap.set('n', '<F9>', '<cmd>gdb ./%:r<CR>', opts)

-- NB: to remove/change these mappings use :mapclear <buffer>
--     see also :h map-<buffer>