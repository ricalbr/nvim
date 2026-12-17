-- Cheatsheet module - open with :lua require('cheatsheet').open()
-- Or bind to a key: vim.keymap.set('n', '<Leader>ch', function() require('cheatsheet').open() end, { desc = 'Open cheatsheet' })

local M = {}

local keymaps = {
    { mode = 'n', lhs = '<Leader>ch', rhs = 'Open cheatsheet', desc = 'Cheatsheet (this window)' },
    { mode = '', lhs = '', rhs = '', desc = '' }, -- spacer
    { mode = 'n', lhs = 'Global Essentials', rhs = '', desc = '━━━━━━━━━━━━━━━━━━━━━' },
    { mode = 'n', lhs = '<Space>', rhs = '<Nop>', desc = 'Leader key' },
    { mode = 'n', lhs = '<C-S>', rhs = 'Save file', desc = 'Save' },
    { mode = { 'i', 'x' }, lhs = '<C-S>', rhs = 'Save & exit to Normal', desc = 'Save and go to Normal mode' },
    { mode = 'i', lhs = 'jk', rhs = '<Esc><Esc>', desc = 'Exit insert mode' },
    { mode = 'n', lhs = '\\', rhs = '<Cmd>bd<CR>', desc = 'Delete buffer' },
    { mode = 'n', lhs = 'J', rhs = 'mzJ`z', desc = 'Join lines (keep cursor)' },
    { mode = { 'n', 'x' }, lhs = 'j / k', rhs = 'gj / gk', desc = 'Move by visual line (wrapped)' },
    { mode = '', lhs = '', rhs = '', desc = '' },
    { mode = 'n', lhs = 'Clipboard', rhs = '', desc = '━━━━━━━━━━━━━━━━━━━━━' },
    { mode = 'x', lhs = 'p', rhs = '"_dP', desc = 'Paste without overriding register' },
    { mode = { 'n', 'x' }, lhs = 'gy', rhs = '"+y', desc = 'Copy to system clipboard' },
    { mode = 'n', lhs = 'gp', rhs = '"+p', desc = 'Paste from system clipboard' },
    { mode = 'x', lhs = 'gp', rhs = '"+P', desc = 'Paste from system clipboard (visual)' },
    { mode = '', lhs = '', rhs = '', desc = '' },
    { mode = 'n', lhs = 'Search & Navigation', rhs = '', desc = '━━━━━━━━━━━━━━━━━━━━━' },
    { mode = 'n', lhs = 'n / N', rhs = 'Smart next/prev (centered)', desc = 'Next/Prev search result' },
    { mode = 'n', lhs = '* / #', rhs = 'Search word under cursor (centered)', desc = 'Search word forward/back' },
    { mode = 'n', lhs = 'g* / g#', rhs = 'Search partial word (centered)', desc = 'Search partial word' },
    { mode = 'n', lhs = '{ / }', rhs = 'Paragraph jump (centered)', desc = 'Paragraph navigation' },
    { mode = 'n', lhs = '<C-u> / <C-d>', rhs = 'Half-page up/down (centered)', desc = 'Scroll half page' },
    { mode = 'x', lhs = 'g/', rhs = '/\\%V', desc = 'Search inside visual selection' },
    { mode = 'v', lhs = '< / >', rhs = '<gv / >gv', desc = 'Indent & keep selection' },
    { mode = 'n', lhs = '<Leader>ss', rhs = 'set spell!', desc = 'Toggle spell check' },
    { mode = '', lhs = '', rhs = '', desc = '' },
    { mode = 'n', lhs = 'Diagnostics', rhs = '', desc = '━━━━━━━━━━━━━━━━━━━━━' },
    { mode = 'n', lhs = '<Leader>q', rhs = 'diagnostic.setloclist', desc = 'Open diagnostic quickfix' },
    { mode = 'n', lhs = '<Leader>k', rhs = 'diagnostic.open_float()', desc = 'Show diagnostic float' },
    { mode = '', lhs = '', rhs = '', desc = '' },
    { mode = 'n', lhs = 'FZF-Lua (Leader)', rhs = '', desc = '━━━━━━━━━━━━━━━━━━━━━' },
    { mode = 'n', lhs = '<Leader>sf', rhs = 'FzfLua files', desc = 'Search Files' },
    { mode = 'n', lhs = '<Leader>sg', rhs = 'FzfLua live_grep', desc = 'Search Grep' },
    { mode = 'n', lhs = '<Leader>sb', rhs = 'FzfLua buffers', desc = 'Search Buffers' },
    { mode = 'n', lhs = '<Leader>sm', rhs = 'FzfLua marks', desc = 'Search Marks' },
    { mode = 'n', lhs = '<Leader>sk', rhs = 'FzfLua keymaps', desc = 'Search Keymaps (built-in)' },
    { mode = 'n', lhs = '<Leader>sw', rhs = 'FzfLua grep_cword', desc = 'Search Word under cursor' },
    { mode = 'n', lhs = '<Leader>sh', rhs = 'FzfLua helptags', desc = 'Search Help Tags' },
    { mode = 'n', lhs = '<Leader>sp', rhs = 'FzfLua spell_suggest', desc = 'Spelling Suggestions' },
    { mode = 'n', lhs = '<Leader>gc', rhs = 'FzfLua git_commits', desc = 'Browse File Commits' },
    { mode = 'n', lhs = '<Leader>gs', rhs = 'FzfLua git_status', desc = 'Browse Git Status' },
    { mode = 'n', lhs = '<Leader>cd', rhs = 'FzfLua lsp_definitions', desc = 'Jump to Definition' },
    { mode = 'n', lhs = '<Leader>ci', rhs = 'FzfLua lsp_implementations', desc = 'Jump to Implementations' },
    { mode = 'n', lhs = '<Leader>cr', rhs = 'FzfLua lsp_references', desc = 'LSP References' },
    { mode = 'n', lhs = '<Leader><Leader>', rhs = 'FzfLua resume', desc = 'Resume last FZF search' },
    { mode = '', lhs = '', rhs = '', desc = '' },
    { mode = 'n', lhs = 'Oil (File Explorer)', rhs = '', desc = '━━━━━━━━━━━━━━━━━━━━━' },
    { mode = 'n', lhs = '<Leader>e', rhs = 'Oil --float .', desc = 'Open Oil in CWD (float)' },
    { mode = 'n', lhs = '<M-h>', rhs = 'actions.select_split', desc = 'Open in horizontal split (in Oil)' },
    { mode = 'n', lhs = '<M-v>', rhs = 'actions.select_vsplit', desc = 'Open in vertical split (in Oil)' },
    { mode = 'n', lhs = 'h', rhs = 'actions.parent', desc = 'Go to parent directory (in Oil)' },
    { mode = 'n', lhs = 'l', rhs = 'actions.select', desc = 'Open file/directory (in Oil)' },
    { mode = '', lhs = '', rhs = '', desc = '' },
    { mode = 'n', lhs = 'Code Runner (Leader r)', rhs = '', desc = '━━━━━━━━━━━━━━━━━━━━━' },
    { mode = 'n', lhs = '<leader>rr', rhs = 'w | RunCode', desc = 'Save and run code' },
    { mode = 'n', lhs = '<leader>rf', rhs = 'w | RunFile', desc = 'Save and run current file' },
    { mode = 'n', lhs = '<leader>rtf', rhs = 'w | RunFile tab', desc = 'Save and run file on new tab' },
    { mode = 'n', lhs = '<leader>rp', rhs = 'w | RunProject', desc = 'Save and run project' },
    { mode = 'n', lhs = '<leader>rc', rhs = 'RunClose', desc = 'Close code runner window' },
    { mode = 'n', lhs = '<leader>crf', rhs = 'CRFiletype', desc = 'Open CodeRunner filetype config' },
    { mode = 'n', lhs = '<leader>crp', rhs = 'CRProjects', desc = 'Open CodeRunner project config' },
    { mode = '', lhs = '', rhs = '', desc = '' },
    { mode = 'n', lhs = 'Mini.surround', rhs = '', desc = '━━━━━━━━━━━━━━━━━━━━━' },
    { mode = 'n', lhs = 'ys', rhs = 'Add surrounding', desc = 'Add surrounding (e.g. ysiw")' },
    { mode = 'n', lhs = 'ds', rhs = 'Delete surrounding', desc = 'Delete surrounding (e.g. ds")' },
    { mode = 'n', lhs = 'cs', rhs = 'Change surrounding', desc = 'Change surrounding (e.g. cs"\' )' },
    { mode = 'x', lhs = 'Sa', rhs = 'Add surrounding (visual)', desc = 'Add surrounding in visual mode' },
    { mode = '', lhs = '', rhs = '', desc = '' },
    { mode = 'n', lhs = 'Mini.snippets (Insert)', rhs = '', desc = '━━━━━━━━━━━━━━━━━━━━━' },
    { mode = 'i', lhs = '<Tab>', rhs = 'Expand snippet (if trigger)', desc = 'Expand snippet at cursor (only with trigger)' },
    { mode = 'i', lhs = '<C-j>', rhs = 'Jump next placeholder', desc = 'Next snippet placeholder' },
    { mode = 'i', lhs = '<C-k>', rhs = 'Jump prev placeholder', desc = 'Previous snippet placeholder' },
    { mode = 'i', lhs = '<C-c>', rhs = 'Stop snippet mode', desc = 'Exit snippet expansion' },
    { mode = '', lhs = '', rhs = '', desc = '' },
    { mode = 'n', lhs = 'Blink.cmp (Insert)', rhs = '', desc = '━━━━━━━━━━━━━━━━━━━━━' },
    { mode = 'i', lhs = '<C-space>', rhs = 'Show/hide completion', desc = 'Trigger completion menu' },
    { mode = 'i', lhs = '<CR>', rhs = 'Accept completion', desc = 'Accept selected item' },
    { mode = 'i', lhs = '<C-e>', rhs = 'Hide completion', desc = 'Dismiss completion menu' },
    { mode = 'i', lhs = '<Tab> / <S-Tab>', rhs = 'Select next/prev', desc = 'Navigate completion menu' },
    { mode = 'i', lhs = '<C-n> / <C-p>', rhs = 'Select next/prev', desc = 'Navigate completion menu' },
    { mode = 'i', lhs = '<C-f> / <C-b>', rhs = 'Scroll docs down/up', desc = 'Scroll documentation' },
    { mode = '', lhs = '', rhs = '', desc = '' },
    { mode = 'n', lhs = 'Treesitter', rhs = '', desc = '━━━━━━━━━━━━━━━━━━━━━' },
    { mode = 'n', lhs = '<C-space>', rhs = 'Incremental selection', desc = 'Init/expand selection' },
    { mode = 'n', lhs = '<bs>', rhs = 'Decrement selection', desc = 'Shrink selection' },
    { mode = '', lhs = '', rhs = '', desc = '' },
    { mode = 'n', lhs = 'Python (buffer-local)', rhs = '', desc = '━━━━━━━━━━━━━━━━━━━━━' },
    { mode = 'n', lhs = '<F7>', rhs = 'Run Python file', desc = 'Run current Python file in terminal' },
    { mode = 'i', lhs = '<F7>', rhs = 'Run Python file', desc = 'Run current Python file (from insert)' },
    { mode = { 'n', 't' }, lhs = '<Leader>tc', rhs = 'Close Python terminal', desc = 'Close Python terminal window' },
    { mode = '', lhs = '', rhs = '', desc = '' },
    { mode = 'n', lhs = 'Plugin Management', rhs = '', desc = '━━━━━━━━━━━━━━━━━━━━━' },
    { mode = 'n', lhs = '<Leader>pc', rhs = 'pack_clean()', desc = 'Remove unused plugins' },
}

local function format_key(lhs)
    if lhs == '' then return '' end
    return string.format('%-25s', lhs)
end

function M.open()
    local lines = {}
    local highlights = {}

    for i, km in ipairs(keymaps) do
        local mode_str = type(km.mode) == 'table' and table.concat(km.mode, ',') or km.mode
        local line = string.format('  %-6s %s  %s', mode_str, format_key(km.lhs), km.desc)

        if km.desc:match('^━') then
            -- Section header
            table.insert(lines, '')
            table.insert(lines, '  ' .. km.lhs)
            table.insert(highlights, { line = #lines, group = 'Title' })
        elseif km.lhs == '' and km.desc == '' then
            -- Spacer
            table.insert(lines, '')
        else
            table.insert(lines, line)
            -- Highlight the key
            if km.lhs ~= '' then
                local key_start = 9 -- "  n      " = 9 chars
                table.insert(highlights, { line = #lines, col_start = key_start, col_end = key_start + #km.lhs, group = 'Special' })
            end
            -- Highlight mode
            table.insert(highlights, { line = #lines, col_start = 2, col_end = 2 + #mode_str, group = 'Comment' })
        end
    end

    -- Create floating window
    local width = 70
    local height = #lines
    local buf = vim.api.nvim_create_buf(false, true)
    vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
    vim.bo[buf].modifiable = false
    vim.bo[buf].buftype = 'nofile'
    vim.bo[buf].bufhidden = 'wipe'
    vim.bo[buf].filetype = 'cheatsheet'

    -- Apply highlights
    local ns = vim.api.nvim_create_namespace('cheatsheet')
    for _, hl in ipairs(highlights) do
        if hl.col_start then
            vim.api.nvim_buf_add_highlight(buf, ns, hl.group, hl.line - 1, hl.col_start, hl.col_end)
        else
            vim.api.nvim_buf_add_highlight(buf, ns, hl.group, hl.line - 1, 0, -1)
        end
    end

    local win = vim.api.nvim_open_win(buf, true, {
        relative = 'editor',
        width = width,
        height = math.min(height, vim.o.lines - 4),
        row = 2,
        col = math.floor((vim.o.columns - width) / 2),
        style = 'minimal',
        border = 'rounded',
        title = ' ⌨  Keymaps Cheatsheet ',
        title_pos = 'center',
    })

    vim.wo[win].wrap = false
    vim.wo[win].cursorline = true

    -- Close on q, <Esc>, or click outside
    local function close()
        if vim.api.nvim_win_is_valid(win) then
            vim.api.nvim_win_close(win, true)
        end
    end

    vim.keymap.set('n', 'q', close, { buffer = buf, nowait = true, silent = true })
    vim.keymap.set('n', '<Esc>', close, { buffer = buf, nowait = true, silent = true })
    vim.keymap.set('n', '<CR>', close, { buffer = buf, nowait = true, silent = true })

    -- Auto-close on cursor move outside
    vim.api.nvim_create_autocmd('WinLeave', {
        buffer = buf,
        once = true,
        callback = close,
    })
end

-- Also provide a command
vim.api.nvim_create_user_command('Cheatsheet', function() M.open() end, { desc = 'Open keymaps cheatsheet' })

return M