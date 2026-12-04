-- markdown

-- markdown specific text format
vim.opt_local.linebreak = true
vim.opt_local.formatoptions:remove({ 't' })

-- keymaps
local opts = { noremap = true, silent = true, buffer = true }
vim.keymap.set('i', '<C-l>', '<c-g>u<Esc>[s1z=`]a<c-g>u', opts)

-- comment string
vim.opt_local.commentstring = '<!-- %s -->'