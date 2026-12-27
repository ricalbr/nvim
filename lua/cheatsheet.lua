-- keymaps cheatsheet, open with <Leader>ch
local M = {}

-- { section, { mode, keys, description }, ... }
local sections = {
    { 'General',
        { 'n',   '<Leader>ch',      'This cheatsheet' },
        { 'nix', '<C-s>',           'Save (and go to Normal mode)' },
        { 'i',   'jk / kj',         'Exit Insert mode' },
        { 'n',   '\\',              'Delete buffer' },
        { 'n',   'q',               'Close help, man, git, quickfix, Oil' },
        { 'n',   '<Leader>pc',      'Remove unused plugins' },
    },
    { 'Italian keyboard (not while typing text)',
        { 'nxo', 'ì',               'Same as =: zì spelling suggestions, ìì indent line' },
        { 'nxo', '-',               'Same as /: search' },
    },
    { 'Editing',
        { 'n',   'J',               'Join lines (keep cursor)' },
        { 'x',   '< / >',           'Indent and keep selection' },
        { 'nx',  'gc / gcc',        'Toggle comment / on line' },
        { 'n',   '[<Space> ]<Space>', 'Add empty line above / below' },
        { 'nx',  'ga / gA',         'Align / with preview' },
        { 'n',   'sa / sd / sr',    'Add / delete / change surrounding' },
        { 'x',   'Sa',              'Add surrounding' },
    },
    { 'Spelling',
        { 'n',   '<Leader>ss',      'Toggle spell checking' },
        { 'i',   '<C-l>',           'Correct the last mistake and keep typing' },
        { 'i',   '<M-a>',           'Add the last mistake to the dictionary' },
        { 'n',   '<Leader>sa',      'Correct word with the first suggestion' },
        { 'n',   '<Leader>sr',      'Repeat the last correction in the whole buffer' },
        { 'n',   '[s / ]s',         'Prev / next mistake' },
        { 'n',   'z=',              'Choose from the suggestions' },
        { 'nx',  'zg / zw',         'Mark word as good / wrong' },
        { 'n',   'zug / zuw',       'Undo zg / zw' },
    },
    { 'Clipboard',
        { 'x',   'p',               'Paste without overriding register' },
        { 'nx',  'gy / gp',         'Copy to / paste from system clipboard' },
    },
    { 'Movement and search',
        { 'nx',  'j / k',           'Move by visual line' },
        { 'n',   '{ / }',           'Prev / next paragraph (centered)' },
        { 'n',   '<C-u> / <C-d>',   'Half page up / down (centered)' },
        { 'n',   'n / N',           'Search forward / backward (centered)' },
        { 'n',   '* / #',           'Search word under cursor (centered)' },
        { 'n',   'g* / g#',         'Search partial word (centered)' },
        { 'x',   'g/',              'Search inside selection' },
    },
    { 'Find',
        { 'n',   '<Leader>sf',      'Find files' },
        { 'n',   '<Leader>sF',      'Find all files, also hidden and git-ignored' },
        { 'n',   '<Leader>sm',      'Find function, method or class, <CR> keeps the map open' },
        { 'n',   '<Leader>sc',      'Find class, <CR> keeps the map open' },
        { 'n',   '<Leader>sg',      'Grep' },
        { 'n',   '<Leader>sG',      'Grep all files' },
        { 'nx',  '<Leader>sw',      'Grep word under cursor' },
        { 'n',   '[q / ]q',         'Prev / next quickfix item' },
        { 'n',   '[b / ]b',         'Prev / next buffer' },
    },
    { 'Oil',
        { 'n',   '<Leader>e',       'Open Oil in the working directory' },
        { 'n',   'h / l',           'Parent directory / open (in Oil)' },
        { 'n',   '<M-h> / <M-v>',   'Open in horizontal / vertical split (in Oil)' },
    },
    { 'Diagnostics and LSP',
        { 'n',   '<Leader>q',       'Diagnostics in quickfix' },
        { 'n',   '<Leader>k',       'Show diagnostic under cursor' },
        { 'n',   '[d / ]d',         'Prev / next diagnostic' },
        { 'n',   'K',               'Hover documentation' },
        { 'n',   'gd',              'Go to definition (also <C-]>)' },
        { 'n',   'grr / gri / grt', 'References / implementation / type' },
        { 'n',   'grn',             'Rename' },
        { 'nx',  'gra',             'Code action' },
        { 'n',   'gO',              'Document symbols' },
    },
    { 'Treesitter',
        { 'xo',  'an / in',         'Expand / shrink selection' },
        { 'x',   '[n / ]n',         'Select prev / next node' },
        { 'n',   'za / zA',         'Toggle fold / recursively' },
        { 'n',   'zR / zM',         'Open / close all folds' },
    },
    { 'Text objects',
        { 'xo',  'a / i + b q f a t', 'Bracket, quote, call, argument, tag' },
        { 'xo',  'aa / ii',         'Next text object' },
        { 'xo',  'al / il',         'Last text object' },
        { 'xo',  'ai / ii',         'Indent scope' },
    },
    { 'Git hunks',
        { 'nx',  'ha / hr',         'Apply / reset hunk' },
        { 'n',   '[h / ]h',         'Prev / next hunk' },
    },
    { 'Completion and snippets',
        { 'i',   '<C-Space>',       'Show / hide completion' },
        { 'i',   '<M-d>',           'Toggle documentation / signature help' },
        { 'i',   '<Tab> / <S-Tab>', 'Next / prev item (also <C-n> / <C-p>)' },
        { 'i',   '<CR> / <C-e>',    'Accept / dismiss' },
        { 'i',   '<C-f> / <C-b>',   'Scroll documentation' },
        { 'i',   '<Tab>',           'Expand the typed snippet, or indent (menu closed)' },
        { 'i',   '<C-j> / <C-k>',   'Next / prev snippet placeholder' },
        { 'i',   '<C-c>',           'Stop snippet' },
    },
    { 'Run code (saves first)',
        { 'n',   '<Leader>rr',      'Run project, or file if there is none' },
        { 'n',   '<Leader>rf',      'Run file' },
        { 'n',   '<Leader>rtf',     'Run file in a new tab' },
        { 'n',   '<Leader>rp',      'Run project' },
        { 'n',   '<Leader>rb',      'Build with :make, errors in quickfix' },
        { 'n',   '<Leader>rc',      '[R]unner [c]lose: stop the program or the watch' },
        { 'n',   '<Leader>crf',     'Edit the run commands' },
    },
    { 'C++',
        { 'n',   '<Leader>rB',      'Compile with -O2' },
        { 'n',   '<Leader>rx',      'Run the compiled program' },
        { 'n',   '<Leader>rd',      'Debug (Termdebug)' },
    },
    { 'TeX, Typst and Markdown',
        { 'n',   '<Leader>o',       'Open PDF' },
        { 'n',   '<Leader>rw',      '[R]unner [w]atch: open PDF, compile at every save' },
        { 'n',   '<Leader>tp/ts/th', 'Export PDF / SVG / HTML (Typst)' },
    },
}

function M.open()
    local lines, highlights = {}, {}
    local function add(line, ...)
        table.insert(lines, line)
        for _, hl in ipairs { ... } do table.insert(highlights, { #lines - 1, unpack(hl) }) end
    end

    for i, section in ipairs(sections) do
        if i > 1 then add('') end
        add('  ' .. section[1], { 'Title', 2, -1 })
        for _, map in ipairs { unpack(section, 2) } do
            local mode, keys, desc = unpack(map)
            local pad = (' '):rep(19 - vim.api.nvim_strwidth(keys)) -- `%-19s` counts the bytes
            add(('  %-4s %s%s %s'):format(mode, keys, pad, desc), { 'Comment', 2, 6 }, { 'Special', 7, 7 + #keys })
        end
    end

    local buf = vim.api.nvim_create_buf(false, true)
    vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
    vim.bo[buf].modifiable = false
    vim.bo[buf].bufhidden = 'wipe'
    vim.bo[buf].filetype = 'cheatsheet'

    local ns = vim.api.nvim_create_namespace('cheatsheet')
    for _, hl in ipairs(highlights) do
        local row, group, from, to = unpack(hl)
        vim.hl.range(buf, ns, group, { row, from }, { row, to })
    end

    local width = 74
    local win = vim.api.nvim_open_win(buf, true, {
        relative = 'editor',
        width = width,
        height = math.min(#lines, vim.o.lines - 4),
        row = 1,
        col = math.floor((vim.o.columns - width) / 2),
        style = 'minimal',
        title = ' ⌨  Keymaps Cheatsheet ',
        title_pos = 'center',
    })
    vim.wo[win].wrap = false
    vim.wo[win].cursorline = true

    local function close()
        if vim.api.nvim_win_is_valid(win) then vim.api.nvim_win_close(win, true) end
    end
    for _, key in ipairs { 'q', '<Esc>', '<CR>' } do
        vim.keymap.set('n', key, close, { buffer = buf, nowait = true })
    end
    vim.api.nvim_create_autocmd('WinLeave', { buffer = buf, once = true, callback = close })
end

return M
