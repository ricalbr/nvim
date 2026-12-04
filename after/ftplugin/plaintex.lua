-- LaTeX

-- tex specific text format
vim.opt_local.linebreak = true
vim.opt_local.formatoptions:remove({ 't' })

-- set compiler
vim.opt_local.makeprg = "pdflatex"

-- keymaps
local opts = { noremap = true, silent = true, buffer = true }

-- spell fix in insert mode (stays in insert mode)
vim.keymap.set('i', '<C-l>', '<c-g>u<Esc>[s1z=`]a<c-g>u', opts)

-- generate the document and open pdf
vim.keymap.set('i', '<F7>', '<Esc><cmd>w <bar> Make % <CR>', opts)
vim.keymap.set('n', '<F7>', '<cmd>w <bar> Make % <CR>', opts)

-- compilation using pdflatex (direct)
vim.keymap.set('i', '<F8>', '<Esc><cmd>w <bar> !pdflatex % <CR>', opts)
vim.keymap.set('n', '<F8>', '<cmd>w <bar> !pdflatex % <CR>', opts)

-- open document
vim.keymap.set('n', '<Leader>o', ':! zathura %<.pdf & <CR><CR>', opts)