-- native file finder, function finder and grep, mapped in keymaps.lua
local M = {}

vim.o.findfunc = "v:lua.require'find'.find"
vim.o.grepprg = 'rg --vimgrep --smart-case --hidden --glob=!.git'

-- files and directories left out when finding all the files
local blacklist = { '.git', '.venv', 'venv', 'node_modules', '__pycache__', '.*_cache', '*.pyc', '*.o' }

M.all = false -- also find hidden and git-ignored files, until the command line is left

function M.find(text, completing)
    -- `:find` runs after `all` is reset: take an existing path as it is
    if not completing and vim.fn.filereadable(text) == 1 then return { text } end
    local cmd = { 'rg', '--files' }
    if M.all then
        vim.list_extend(cmd, { '--hidden', '--no-ignore' })
        for _, name in ipairs(blacklist) do table.insert(cmd, '--glob=!' .. name) end
    end
    local files = vim.fn.systemlist(cmd)
    return text == '' and files or vim.fn.matchfuzzy(files, text)
end

local function is_class(node) return node:type():find('^class_') or node:type():find('^struct_') end

-- class of a function and its line: the class or struct around it, or the table in lua (`M.find`)
local function class_of(node)
    local parent = node:parent()
    local owner = parent:field('table')[1]
    while parent and not owner do
        owner = is_class(parent) and parent:field('name')[1]
        parent = parent:parent()
    end
    if owner then return vim.treesitter.get_node_text(owner, 0), owner:start() + 1 end
end

-- functions of the current file grouped by class, as items of the command line menu
---@return { word: string, abbr: string, menu: string, line: integer, class: string, title: boolean? }[]
local function functions()
    local parser = vim.treesitter.get_parser(0, nil, { error = false })
    local query = parser and vim.treesitter.query.get(parser:lang(), 'locals')
    if not parser or not query then return {} end

    local icon = MiniIcons and MiniIcons.get('lsp', 'class') .. ' ' or '' -- loaded after the first screen
    local groups = { {} } -- functions without a class come first
    local by_class = { [''] = groups[1] }
    local function add(class, line, name, abbr)
        local item = { word = name .. ':' .. line, abbr = abbr, menu = tostring(line), line = line, class = class }
        table.insert(by_class[class], item)
        return item
    end
    local function add_class(class, line)
        if by_class[class] then return end
        by_class[class] = {}
        table.insert(groups, by_class[class])
        add(class, line, class, icon .. class).title = true
    end

    local last -- a method can be captured twice: keep the first name of each line
    for id, node in query:iter_captures(parser:parse()[1]:root(), 0) do
        local kind, line = query.captures[id], node:start() + 1
        if line ~= last and (kind == 'local.definition.function' or kind == 'local.definition.method') then
            last = line
            local name = vim.treesitter.get_node_text(node, 0):gsub('%s+', ' ')
            local class, class_line = class_of(node)
            local scope, method = name:match('^(.+)::([^:]+)$') -- c++ methods defined outside of the class
            if scope then class, name = scope:gsub('<.*', ''):match('[^:]+$') or scope, method end
            if class then add_class(class, class_line or line) end -- without the definition, go to the first function
            add(class or '', line, name, class and '  ' .. name or name)
        elseif kind == 'local.definition.type' then
            local parent = node:parent()
            -- without a body it is only a use of the class, or a declaration
            if is_class(parent) and parent:field('body')[1] then
                add_class(vim.treesitter.get_node_text(node, 0), line)
            end
        end
    end
    return vim.iter(groups):flatten():totable()
end

-- all the functions grouped by class, or the functions and classes that match `text`, best first
local function match_functions(text)
    local items = functions()
    if text == '' then return items end
    for _, item in ipairs(items) do
        if not item.title then item.abbr, item.menu = vim.trim(item.abbr), item.menu .. '  ' .. item.class end
    end
    return vim.fn.matchfuzzy(items, text, { key = 'word' })
end

local function jump(line) vim.cmd('normal! ' .. line .. 'G^zvzz') end

-- the argument is `name:line`, or a part of the name
vim.api.nvim_create_user_command('Func', function(cmd)
    local match = match_functions(cmd.args)[1]
    local line = cmd.args:match(':(%d+)$') or (match and match.line)
    if not line then return vim.notify('No function found', vim.log.levels.WARN) end
    jump(line)
end, { nargs = 1, complete = match_functions, desc = 'Go to a function or class of the current file' })

-- toggle a floating window with the functions of the current file, grouped by class
function M.outline()
    local items = functions()
    if #items == 0 then return vim.notify('No function found', vim.log.levels.WARN) end

    local rows, width = {}, 30
    local cursor, current, nearest = vim.fn.line('.'), 1, 0
    for row, item in ipairs(items) do
        rows[row] = ' ' .. (item.title and item.class or item.abbr) -- the title color is enough here
        width = math.max(width, vim.fn.strdisplaywidth(rows[row]) + #item.menu + 3)
        if item.line <= cursor and item.line >= nearest then current, nearest = row, item.line end
    end
    width = math.min(width, vim.o.columns - 4)

    local buf = vim.api.nvim_create_buf(false, true)
    vim.api.nvim_buf_set_lines(buf, 0, -1, false, rows)
    local ns = vim.api.nvim_create_namespace('outline')
    for row, item in ipairs(items) do
        vim.api.nvim_buf_set_extmark(buf, ns, row - 1, 0, {
            line_hl_group = item.title and 'Title' or nil,
            virt_text = { { item.menu .. ' ', 'Comment' } },
            virt_text_pos = 'right_align',
        })
    end
    vim.bo[buf].modifiable = false
    vim.bo[buf].bufhidden = 'wipe'
    local win = vim.api.nvim_open_win(buf, true, {
        relative = 'editor',
        width = width,
        height = math.min(#rows, vim.o.lines - 6),
        row = 1,
        col = math.floor((vim.o.columns - width) / 2),
        style = 'minimal',
        title = ' Functions ',
        title_pos = 'center',
    })
    vim.wo[win].wrap = false
    vim.wo[win].cursorline = true
    vim.api.nvim_win_set_cursor(win, { current, 0 })

    local function close()
        if vim.api.nvim_win_is_valid(win) then vim.api.nvim_win_close(win, true) end
    end
    for _, key in ipairs { 'q', '<Esc>', '<Leader>m' } do
        vim.keymap.set('n', key, close, { buffer = buf, nowait = true })
    end
    vim.keymap.set('n', '<CR>', function()
        local line = items[vim.fn.line('.')].line
        close()
        jump(line)
    end, { buffer = buf })
    vim.api.nvim_create_autocmd('WinLeave', { buffer = buf, once = true, callback = close })
end

-- `find` or `Func`, if it is the command being typed
local function finder()
    local cmd = vim.fn.getcmdline():match('^(%a+) ')
    return (cmd == 'find' or cmd == 'Func') and cmd
end

-- show the matches while typing
vim.api.nvim_create_autocmd('CmdlineChanged', {
    pattern = ':',
    callback = function()
        if finder() then vim.fn.wildtrigger() end
    end,
})

-- <CR> opens the selected match, the first one by default
vim.api.nvim_create_autocmd('CmdlineLeavePre', {
    pattern = ':',
    callback = function()
        local info = vim.fn.cmdcomplete_info()
        local match = info.pum_visible == 1 and info.matches[info.selected + 1]
        local cmd = finder()
        if vim.v.char == '\r' and match and cmd then
            vim.fn.setcmdline(cmd .. ' ' .. (cmd == 'find' and vim.fn.fnameescape(match) or match))
        end
    end,
})

vim.api.nvim_create_autocmd('CmdlineLeave', { pattern = ':', callback = function() M.all = false end })

-- grep
local function grep(pattern)
    if not pattern or pattern == '' then return end
    vim.cmd.grep {
        args = { '--', vim.fn.shellescape(pattern) },
        bang = true,
        magic = { file = false, bar = false }, -- keep `%`, `#` and `|` literal
        mods = { silent = true },
    }
    vim.cmd.copen()
end

function M.grep() vim.ui.input({ prompt = 'Grep: ' }, grep) end

function M.grep_word() grep(vim.fn.expand('<cword>')) end

return M
