-- typst

-- typst specific text format
vim.opt_local.linebreak = true
vim.opt_local.formatoptions:remove({ 't' })

-- set compiler
vim.opt_local.makeprg = "typst compile"

-- keymaps
local opts = { noremap = true, silent = true, buffer = true }

-- spell fix in insert mode (stays in insert mode)
vim.keymap.set('i', '<C-l>', '<c-g>u<Esc>[s1z=`]a<c-g>u', opts)

-- compile document
vim.keymap.set('i', '<F7>', '<Esc><cmd>w <bar> Make % <CR>', opts)
vim.keymap.set('n', '<F7>', '<cmd>w <bar> Make % <CR>', opts)

-- compile with watch mode
vim.keymap.set('i', '<F8>', '<Esc><cmd>w <bar> !typst watch % <CR>', opts)
vim.keymap.set('n', '<F8>', '<cmd>w <bar> !typst watch % <CR>', opts)

-- open document (PDF)
vim.keymap.set('n', '<Leader>o', ':! zathura %<.pdf & <CR><CR>', opts)

-- typst LSP commands
vim.keymap.set('n', '<Leader>tp', '<Cmd>TinymistExportPdf<CR>', { buffer = true, desc = 'Export PDF' })
vim.keymap.set('n', '<Leader>ts', '<Cmd>TinymistExportSvg<CR>', { buffer = true, desc = 'Export SVG' })
vim.keymap.set('n', '<Leader>th', '<Cmd>TinymistExportHtml<CR>', { buffer = true, desc = 'Export HTML' })