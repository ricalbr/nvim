-- markdown

-- markdown specific text format
vim.opt_local.linebreak = true
vim.opt_local.formatoptions:remove({ 't' })

-- comment string
vim.opt_local.commentstring = '<!-- %s -->'

-- keymaps: the global ones are in lua/keymaps.lua
local function map(lhs, rhs, desc) vim.keymap.set('n', lhs, rhs, { buffer = true, desc = desc }) end

-- open the PDF and compile at every save, until <Leader>rc
-- pandoc has no watch mode: check the modification time of the file
map('<Leader>rw', function()
    local runner = require 'runner'
    runner.watch(([[
        while :; do
            new=$(stat -c %%y "$file")
            [ "$new" = "$old" ] || { old=$new; %s && echo "compiled $stem.pdf"; }
            sleep 0.5
        done]]):format(runner.commands.markdown))
end, '[R]unner [w]atch: compile at every save')

-- open document (PDF)
map('<Leader>o', '<Cmd>silent !zathura %:p:r:S.pdf >/dev/null 2>&1 &<CR>', 'Open PDF')
