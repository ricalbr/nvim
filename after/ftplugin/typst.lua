-- typst

-- typst specific text format
vim.opt_local.linebreak = true
vim.opt_local.formatoptions:remove({ 't' })

-- make program, run by <Leader>rb
vim.opt_local.makeprg = 'typst compile %:S'

-- keymaps: the global ones are in lua/keymaps.lua
local function map(lhs, rhs, desc) vim.keymap.set('n', lhs, rhs, { buffer = true, desc = desc }) end

-- open the PDF and compile at every save, until <Leader>rc
map('<Leader>rw', function() require('runner').watch 'typst watch "$file"' end, '[R]unner [w]atch: compile at every save')

-- open document (PDF)
map('<Leader>o', '<Cmd>silent !zathura %:p:r:S.pdf >/dev/null 2>&1 &<CR>', 'Open PDF')

-- typst LSP commands
map('<Leader>tp', '<Cmd>ExportPdf<CR>', 'Export PDF')
map('<Leader>ts', '<Cmd>ExportSvg<CR>', 'Export SVG')
map('<Leader>th', '<Cmd>ExportHtml<CR>', 'Export HTML')
