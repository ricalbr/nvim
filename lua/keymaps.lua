-- key bindings
local keymap = vim.keymap.set
local opts = { noremap = true, silent = true }

-- keymaps for better default experience
keymap('i', 'jk', '<Esc><Esc>', opts)
keymap('n', '\\', '<cmd>bd<CR>', opts)

-- map C-s to save the file, in all the modes
keymap('n', '<C-S>', '<Cmd>silent! update | redraw<CR>', { desc = 'Save' })
keymap({ 'i', 'x' }, '<C-S>', '<Esc><Cmd>silent! update | redraw<CR>', { desc = 'Save and go to Normal mode' })

-- keep searches centered on screen
local keys_to_center = { 'n', 'N', '*', '#', 'g*', 'g#', '{', '}', '<C-u>', '<C-d>' }
for _, key in ipairs(keys_to_center) do
    keymap('n', key, key .. 'zz', opts)
end

-- toggle spell
keymap('n', '<Leader>ss', '<Cmd>set spell!<CR>', { desc = 'Toggle spell checking' })

-- join lines keeping the cursor position
keymap('n', 'J', 'mzJ`z', opts)

-- move vertically by visual line (don't skip wrapped lines)
keymap({ 'n', 'x' }, 'k', [[v:count == 0 ? 'gk' : 'k']], { expr = true, silent = true })
keymap({ 'n', 'x' }, 'j', [[v:count == 0 ? 'gj' : 'j']], { expr = true, silent = true })

-- Copy/paste with system clipboard
keymap('x', 'p', [["_dP]], { desc = 'Paste without overriding register' }) -- paste in visual mode without yanking selection
keymap({ 'n', 'x' }, 'gy', '"+y', { desc = 'Copy to system clipboard' })
keymap('n', 'gp', '"+p', { desc = 'Paste from system clipboard' })
keymap('x', 'gp', '"+P', { desc = 'Paste from system clipboard' }) -- paste in visual with `P` to not copy selected text (`:h v_P`)

-- Search inside visually highlighted text. Use `silent = false` for it to make effect immediately.
keymap('x', 'g/', '<esc>/\\%V', { silent = false, desc = 'Search inside visual selection' })

-- retain visual selection after `>` or `<`
keymap('v', '<', '<gv', opts)
keymap('v', '>', '>gv', opts)

-- no K or arrow keys
keymap('n', '<K>', '<NOP>', opts)
local keys_to_disable = { '<Down>', '<Up>', '<Left>', '<Right>' }
for _, key in ipairs(keys_to_disable) do
    keymap({ 'n', 'i' }, key, '<NOP>', opts)
end

-- diagnostic keymaps
keymap('n', '<Leader>q', vim.diagnostic.setloclist, { desc = 'Open diagnostic Quickfix list' })
keymap('n', '<Leader>k', '<Cmd>lua vim.diagnostic.open_float()<CR>', { desc = 'Open diagnostic float' })

-- https://github.com/mhinz/vim-galore#saner-behavior-of-n-and-n
-- stylua: ignore start
keymap('n', 'n', "'Nn'[v:searchforward].'zv'", { expr = true, desc = 'Next Search Result' })
keymap('x', 'n', "'Nn'[v:searchforward]", { expr = true, desc = 'Next Search Result' })
keymap('o', 'n', "'Nn'[v:searchforward]", { expr = true, desc = 'Next Search Result' })
keymap('n', 'N', "'nN'[v:searchforward].'zv'", { expr = true, desc = 'Prev Search Result' })
keymap('x', 'N', "'nN'[v:searchforward]", { expr = true, desc = 'Prev Search Result' })
keymap('o', 'N', "'nN'[v:searchforward]", { expr = true, desc = 'Prev Search Result' })

-- fzf-lua
keymap('n', '<Leader>sf', '<Cmd>FzfLua files<CR>', { desc = 'Search Files' })
keymap('n', '<Leader>sg', '<Cmd>FzfLua live_grep<CR>', { desc = 'Search Grep' })
keymap('n', '<Leader>sm', '<Cmd>FzfLua marks<CR>', { desc = 'Search Marks' })
keymap('n', '<Leader>sk', '<Cmd>FzfLua keymaps<CR>', { desc = 'Search Keymaps' })
keymap('n', '<Leader>sb', '<Cmd>FzfLua buffers<CR>', { desc = 'Search Buffers' })
keymap('n', '<Leader>sw', '<Cmd>FzfLua grep_cword<CR>', { desc = 'Search Word' })
keymap('n', '<Leader>sh', '<Cmd>FzfLua helptags<CR>', { desc = 'Search Help Tags' })
keymap('n', '<Leader>sp', '<Cmd>FzfLua spell_suggest<CR>', { desc = 'Spelling Suggestions' })
keymap('n', '<Leader>gc', '<Cmd>FzfLua git_commits<CR>', { desc = 'Browse File Commits' })
keymap('n', '<Leader>gs', '<Cmd>FzfLua git_status<CR>', { desc = 'Browse Git Status' })
keymap('n', '<Leader>cd', '<Cmd>FzfLua lsp_definitions<CR>', { desc = 'Jump to Definition' })
keymap('n', '<Leader>ci', '<Cmd>FzfLua lsp_implementations<CR>', { desc = 'Jump to Implementations' })
keymap('n', '<Leader>cr', '<Cmd>FzfLua lsp_references <CR>', { desc = 'LSP References' })
keymap('n', '<Leader><Leader>', '<Cmd>FzfLua resume<CR>', { desc = 'Resume FZF search' })
-- stylua: ignore end

-- oil
keymap('n', '<Leader>e', '<Cmd>Oil --float . <CR>', { desc = 'Open Oil on current working directory' })

-- remove unused package
local function pack_clean()
    local active_plugins = {}
    local unused_plugins = {}

    for _, plugin in ipairs(vim.pack.get()) do
        active_plugins[plugin.spec.name] = plugin.active
    end

    for _, plugin in ipairs(vim.pack.get()) do
        if not active_plugins[plugin.spec.name] then
            table.insert(unused_plugins, plugin.spec.name)
        end
    end

    if #unused_plugins == 0 then
        print("No unused plugins.")
        return
    end

    local choice = vim.fn.confirm("Remove unused plugins?", "&Yes\n&No", 2)
    if choice == 1 then
        vim.pack.del(unused_plugins)
    end
end
keymap("n", "<Leader>pc", pack_clean, { desc = 'Remove unused plugins' })

-- code_runner
keymap('n', '<Leader>rr', '<Cmd>RunCode<CR>', { noremap = true, silent = false })
keymap('n', '<Leader>rf', '<Cmd>RunFile<CR>', { noremap = true, silent = false })
keymap('n', '<Leader>rft', '<Cmd>RunFile tab<CR>', { noremap = true, silent = false })
keymap('n', '<Leader>rp', '<Cmd>RunProject<CR>', { noremap = true, silent = false })
keymap('n', '<Leader>rc', '<Cmd>RunClose<CR>', { noremap = true, silent = false })
keymap('n', '<Leader>crf', '<Cmd>CRFiletype<CR>', { noremap = true, silent = false })
keymap('n', '<Leader>crp', '<Cmd>CRProjects<CR>', { noremap = true, silent = false })

-- cheatsheet
keymap('n', '<Leader>ch', function() require('cheatsheet').open() end, { desc = 'Open keymaps cheatsheet' })
