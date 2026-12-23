-- markdown

-- markdown specific text format
vim.opt_local.linebreak = true
vim.opt_local.formatoptions:remove({ 't' })

-- comment string
vim.opt_local.commentstring = '<!-- %s -->'