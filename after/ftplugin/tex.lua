-- LaTeX

-- tex specific text format
vim.opt_local.linebreak = true
vim.opt_local.formatoptions:remove({ 't' })

-- make program, run by <Leader>rb: same as the one in lua/runner.lua, with errors in quickfix
vim.opt_local.makeprg = 'latexmk -pdf -cd -interaction=nonstopmode -file-line-error %:S'

-- keymaps: the global ones are in lua/keymaps.lua
local function map(lhs, rhs, desc) vim.keymap.set('n', lhs, rhs, { buffer = true, desc = desc }) end

-- open the PDF and compile at every save, until <Leader>rc
map('<Leader>rw', function()
    require('runner').watch 'latexmk -pvc -view=none -pdf -cd -interaction=nonstopmode -file-line-error "$file"'
end, '[R]unner [w]atch: compile at every save')

-- open document (PDF)
map('<Leader>o', '<Cmd>silent !zathura %:p:r:S.pdf >/dev/null 2>&1 &<CR>', 'Open PDF')
