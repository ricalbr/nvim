-- global key bindings; filetype specific ones are in after/ftplugin
-- keep lua/cheatsheet.lua in sync
local keymap = vim.keymap.set
local opts = { silent = true }

-- general
keymap({ 'n', 'v' }, '<Space>', '<Nop>', opts)
keymap('i', 'jk', '<Esc><Esc>', opts)
keymap('i', 'kj', '<Esc><Esc>', opts)
keymap('n', '\\', '<Cmd>bd<CR>', { desc = 'Delete buffer' })
keymap('n', '<C-S>', '<Cmd>silent! update | redraw<CR>', { desc = 'Save' })
keymap({ 'i', 'x' }, '<C-S>', '<Esc><Cmd>silent! update | redraw<CR>', { desc = 'Save and go to Normal mode' })
keymap('n', '<Leader>ch', function() require('cheatsheet').open() end, { desc = 'Open keymaps cheatsheet' })
for _, key in ipairs { '<Down>', '<Up>', '<Left>', '<Right>' } do
    keymap({ 'n', 'i' }, key, '<Nop>', opts)
end

-- italian keyboard: easier keys for symbols that need Shift (`langmap` is not used while typing text)
vim.o.langmap = 'ì='
keymap({ 'n', 'x', 'o' }, '-', '/', { desc = 'Search' })
keymap('n', 'gd', '<C-]>', { desc = 'Go to definition' })

-- spelling
keymap('n', '<Leader>ss', '<Cmd>set spell!<CR>', { desc = 'Toggle spell checking' })
keymap('n', '<Leader>sa', '1z=', { desc = 'Correct word with the first suggestion' })
keymap('n', '<Leader>sr', '<Cmd>spellrepall<CR>', { desc = 'Repeat the last correction in the whole buffer' })
-- `normal!` inside `pcall`: without mistakes nothing changes, and typing goes on in Insert mode
keymap('i', '<C-l>', [[<C-g>u<Esc><Cmd>lua pcall(vim.cmd, 'normal! [s1z=')<CR>`]a<C-g>u]], { silent = true, desc = 'Correct the last mistake' })
keymap('i', '<M-a>', [[<Esc><Cmd>lua pcall(vim.cmd, 'normal! [szg')<CR>gi]], { silent = true, desc = 'Add the last mistake to the dictionary' })

-- editing
keymap('n', 'J', 'mzJ`z', { desc = 'Join lines keeping the cursor position' })
keymap('v', '<', '<gv', opts)
keymap('v', '>', '>gv', opts)
keymap('x', 'Sa', [[:<C-u>lua MiniSurround.add('visual')<CR>]], { silent = true, desc = 'Add surrounding' })

-- movement: by visual line (don't skip wrapped lines), centered on screen
keymap({ 'n', 'x' }, 'k', [[v:count == 0 ? 'gk' : 'k']], { expr = true, silent = true })
keymap({ 'n', 'x' }, 'j', [[v:count == 0 ? 'gj' : 'j']], { expr = true, silent = true })
for _, key in ipairs { '*', '#', 'g*', 'g#', '{', '}', '<C-u>', '<C-d>' } do
    keymap('n', key, key .. 'zz', opts)
end

-- search: `n` always goes forward and `N` backward
-- https://github.com/mhinz/vim-galore#saner-behavior-of-n-and-n
keymap('n', 'n', "'Nn'[v:searchforward].'zvzz'", { expr = true, desc = 'Next search result' })
keymap('n', 'N', "'nN'[v:searchforward].'zvzz'", { expr = true, desc = 'Prev search result' })
keymap({ 'x', 'o' }, 'n', "'Nn'[v:searchforward]", { expr = true, desc = 'Next search result' })
keymap({ 'x', 'o' }, 'N', "'nN'[v:searchforward]", { expr = true, desc = 'Prev search result' })
-- not silent, for it to take effect immediately
keymap('x', 'g/', '<Esc>/\\%V', { desc = 'Search inside visual selection' })

-- clipboard
keymap('x', 'p', [["_dP]], { desc = 'Paste without overriding register' })
keymap({ 'n', 'x' }, 'gy', '"+y', { desc = 'Copy to system clipboard' })
keymap('n', 'gp', '"+p', { desc = 'Paste from system clipboard' })
keymap('x', 'gp', '"+P', { desc = 'Paste from system clipboard' })

-- find files, functions and text
keymap('n', '<Leader>sf', ':find ', { desc = 'Find files' })
keymap('n', '<Leader>sF', '<Cmd>lua require("find").all = true<CR>:find ', { desc = 'Find all files, also hidden and git-ignored' })
keymap('n', '<Leader>sm', ':Func ', { desc = 'Find function, method or class, <CR> keeps the map open' })
keymap('n', '<Leader>sc', ':Class ', { desc = 'Find class, <CR> keeps the map open' })
keymap('n', '<Leader>sg', function() require('find').grep() end, { desc = 'Grep' })
keymap('n', '<Leader>sG', function() require('find').grep_all() end, { desc = 'Grep all files' })
keymap({ 'n', 'v' }, '<Leader>sw', function() require('find').grep_word() end, { desc = 'Grep word under cursor' })
keymap('n', '<Leader>e', '<Cmd>Oil --float .<CR>', { desc = 'Open Oil on current working directory' })

-- diagnostics
keymap('n', '<Leader>q', function() vim.diagnostic.setqflist() end, { desc = 'Open diagnostic Quickfix list' })
keymap('n', '<Leader>k', function() vim.diagnostic.open_float() end, { desc = 'Open diagnostic float' })

-- run code, see runner.lua; all of them save the file first
keymap('n', '<Leader>rr', function()
    local runner = require 'runner'
    if not runner.project() then runner.file() end
end, { desc = 'Run project, or file if there is none' })
keymap('n', '<Leader>rf', function() require('runner').file() end, { desc = 'Run file' })
keymap('n', '<Leader>rtf', function() require('runner').file(true) end, { desc = 'Run file in a new tab' })
keymap('n', '<Leader>rp', function()
    if not require('runner').project() then vim.notify('No project found', vim.log.levels.WARN) end
end, { desc = 'Run project' })
keymap('n', '<Leader>rc', function() require('runner').close() end, { desc = '[R]unner [c]lose: stop the program or the watch' })
-- 'makeprg' is set for each filetype in after/ftplugin
keymap('n', '<Leader>rb', '<Cmd>update <bar> make<CR>', { desc = 'Build with :make, errors in quickfix' })
keymap('n', '<Leader>crf', function() vim.cmd.edit(vim.fn.stdpath 'config' .. '/lua/runner.lua') end, { desc = 'Edit the run commands' })

-- remove plugins that are on disk but not in the config
keymap('n', '<Leader>pc', function()
    local unused = {}
    for _, plugin in ipairs(vim.pack.get(nil, { info = false })) do
        if not plugin.active then table.insert(unused, plugin.spec.name) end
    end
    if #unused == 0 then
        print('No unused plugins.')
    elseif vim.fn.confirm('Remove unused plugins?\n' .. table.concat(unused, '\n'), '&Yes\n&No', 2) == 1 then
        vim.pack.del(unused)
    end
end, { desc = 'Remove unused plugins' })
