-- c++
vim.opt_local.softtabstop = 4
vim.opt_local.expandtab = true
vim.opt_local.fileformat = 'unix'
vim.opt_local.foldlevel = 99
vim.opt_local.commentstring = '//%s' -- avoid /*%s*/ commstring

-- make program (compile with sanitizers), run by <Leader>rb
vim.opt_local.makeprg =
'g++ -std=c++17 -Wshadow -Wall -g -I include %:S -fsanitize=address -fsanitize=undefined -D_GLIBCXX_DEBUG -o %:r:S'

-- keymaps: the global ones are in lua/keymaps.lua, $file, $dir and $stem in lua/runner.lua
local function map(lhs, rhs, desc) vim.keymap.set('n', lhs, rhs, { buffer = true, desc = desc }) end

-- compile with -O2 flag (optimized)
map('<Leader>rB', function()
    require('runner').run 'g++ -std=c++17 -Wshadow -Wall -O2 -Wno-unused-result -I include "$file" -o "$dir/$stem"'
end, 'Compile with -O2')

-- execute what <Leader>rb or <Leader>rB compiled
map('<Leader>rx', function() require('runner').run '"$dir/$stem"' end, 'Run the compiled program')
