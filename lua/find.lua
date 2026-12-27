-- native file finder, function finder and grep, mapped in keymaps.lua
local M = {}

vim.o.findfunc = "v:lua.require'find'.find"
vim.o.grepprg = 'rg --vimgrep --smart-case --hidden --glob=!.git'

-- files and directories left out when finding or grepping all the files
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

local used = {
    ['local.definition.function'] = true,
    ['local.definition.method'] = true,
    ['local.definition.field'] = true,
    ['local.definition.type'] = true,
}

-- functions, methods and attributes of the current file, grouped by class; only the classes for `:Class`
---@return { name: string, kind: string, line: integer, row: integer, class: string }[]
local function functions(cmd)
    local parser = vim.treesitter.get_parser(0, nil, { error = false })
    local query = parser and vim.treesitter.query.get(parser:lang(), 'locals')
    if not parser or not query then return {} end
    -- most of the captures are references and scopes: without them it is 10 times faster
    for _, name in ipairs(query.captures) do
        if not used[name] then query.query:disable_capture(name) end
    end

    local groups = { {} } -- functions without a class come first
    local by_class = { [''] = groups[1] }
    local function add(class, line, name, kind)
        table.insert(by_class[class], { name = name, kind = kind, line = line, class = class })
    end
    local function add_class(class, line)
        if by_class[class] then return end
        by_class[class] = {}
        table.insert(groups, by_class[class])
        add(class, line, class, 'class')
    end

    local last -- a method can be captured twice: keep the first name of each line
    local fields = {} -- an attribute can be assigned many times: keep the first one
    for id, node in query:iter_captures(parser:parse()[1]:root(), 0) do
        local kind, line = query.captures[id], node:start() + 1
        if line ~= last and (kind == 'local.definition.function' or kind == 'local.definition.method') then
            last = line
            local name = vim.treesitter.get_node_text(node, 0):gsub('%s+', ' ')
            local class, class_line = class_of(node)
            local scope, method = name:match('^(.+)::([^:]+)$') -- c++ methods defined outside of the class
            if scope then class, name = scope:gsub('<.*', ''):match('[^:]+$') or scope, method end
            if class then add_class(class, class_line or line) end -- without the definition, go to the first function
            add(class or '', line, name, class and 'method' or 'function')
        elseif kind == 'local.definition.field' then
            local name, class, class_line = vim.treesitter.get_node_text(node, 0), class_of(node)
            local object = node:parent():field('object')[1] -- python: only `self.name`, not `other.name`
            local own = not object or vim.treesitter.get_node_text(object, 0) == 'self'
            if class and own and not fields[class .. '.' .. name] then
                fields[class .. '.' .. name] = true
                add_class(class, class_line)
                add(class, line, name, 'field')
            end
        elseif kind == 'local.definition.type' then
            local parent = node:parent()
            -- without a body it is only a use of the class, or a declaration
            if is_class(parent) and parent:field('body')[1] then
                add_class(vim.treesitter.get_node_text(node, 0), line)
            end
        end
    end
    local items = vim.iter(groups):flatten():totable()
    if cmd == 'Class' then items = vim.tbl_filter(function(item) return item.kind == 'class' end, items) end
    for row, item in ipairs(items) do item.row = row end
    return items
end

local function best_match(items, text) return vim.fn.matchfuzzy(items, text, { key = 'name' })[1] end

-- the items that match `text`, in the order of the map, each one under its class
local function filter(items, text)
    if text == '' then return items end
    local rows, classes = {}, {}
    for _, item in ipairs(vim.fn.matchfuzzy(items, text, { key = 'name' })) do
        rows[item.row], classes[item.class] = true, true
    end
    return vim.tbl_filter(function(item)
        return rows[item.row] or (item.kind == 'class' and classes[item.class])
    end, items)
end

local function jump(line) vim.cmd('normal! ' .. line .. 'G^zvzz') end

local titles = { Func = ' Functions ', Class = ' Classes ' } -- commands that open the map
local map = { win = -1, items = {} } -- floating window with the functions of the current file

local function map_focused() return vim.api.nvim_get_current_win() == map.win end

local function close_map()
    if vim.api.nvim_win_is_valid(map.win) then vim.api.nvim_win_close(map.win, true) end
end

local function map_row(item)
    return (item.kind == 'method' or item.kind == 'field') and '   ' .. item.name or ' ' .. item.name
end

local function map_height(items) return math.max(1, math.min(#items, vim.o.lines - 6)) end

-- write the items in the map, and select the one with the given `row`
local function draw_map(buf, items, selected)
    vim.bo[buf].modifiable = true
    vim.api.nvim_buf_set_lines(buf, 0, -1, false, vim.tbl_map(map_row, items))
    vim.bo[buf].modifiable = false
    local ns = vim.api.nvim_create_namespace('map')
    vim.api.nvim_buf_clear_namespace(buf, ns, 0, -1)
    for row, item in ipairs(items) do
        local icon, color = '', nil
        if MiniIcons then icon, color = MiniIcons.get('lsp', item.kind) end -- loaded after the first screen
        vim.api.nvim_buf_set_extmark(buf, ns, row - 1, 0, {
            end_col = #map_row(item),
            hl_group = item.kind == 'class' and '@markup.strong' or nil,
            virt_text = { { item.line .. ' ', 'Comment' }, { icon .. ' ', color } },
            virt_text_pos = 'right_align',
            hl_mode = 'combine', -- keep the background of the selection
        })
        if item.row == selected then vim.api.nvim_win_set_cursor(map.win, { row, 0 }) end
    end
    vim.wo[map.win].cursorline = #items > 0
end

-- open the map on the function under the cursor
local function open_map(cmd, focus)
    local items = functions(cmd)
    if #items == 0 then return false end

    local width = 30
    local cursor, current, nearest = vim.fn.line('.'), 1, 0
    for row, item in ipairs(items) do
        width = math.max(width, vim.fn.strdisplaywidth(map_row(item)) + #tostring(item.line) + 6)
        if item.line <= cursor and item.line >= nearest then current, nearest = row, item.line end
    end
    width = math.min(width, vim.o.columns - 4)

    local buf = vim.api.nvim_create_buf(false, true)
    vim.bo[buf].bufhidden = 'wipe'
    map.cmd, map.items, map.current = cmd, items, current
    map.win = vim.api.nvim_open_win(buf, focus, {
        relative = 'editor',
        width = width,
        height = map_height(items),
        row = 1,
        col = math.floor((vim.o.columns - width) / 2),
        style = 'minimal',
        title = titles[cmd],
        title_pos = 'center',
    })
    vim.wo[map.win].wrap = false
    vim.wo[map.win].winhighlight = 'CursorLine:CursorLineNr' -- the selection glows as the current line number
    draw_map(buf, items, current)
    if not focus then return true end

    for _, key in ipairs { 'q', '<Esc>' } do
        vim.keymap.set('n', key, close_map, { buffer = buf, nowait = true })
    end
    vim.keymap.set('n', '<CR>', function()
        local line = items[vim.fn.line('.')].line
        close_map()
        jump(line)
    end, { buffer = buf })
    vim.api.nvim_create_autocmd('WinLeave', { buffer = buf, once = true, callback = close_map })
    return true
end

-- `:Func name` goes to the best match, `:Func` toggles the map; `:Class` does the same with the classes
for name in pairs(titles) do
    vim.api.nvim_create_user_command(name, function(cmd)
        local toggle_off = map_focused() and map.cmd == name
        close_map()
        if cmd.args == '' then
            if toggle_off or open_map(name, true) then return end
        else
            local match = best_match(functions(name), cmd.args)
            if match then return jump(match.line) end
        end
        vim.notify('Nothing found', vim.log.levels.WARN)
    end, { nargs = '?', desc = 'Go to a match in the current file, or toggle the map' })
end

-- while typing `:Func name` or `:Class name`, show only the matches in the map, with the best one selected
local function preview_map()
    if map_focused() then return end
    local cmd, text = vim.fn.getcmdline():match('^(%a+)%s+(.*)$')
    if not titles[cmd] or cmd ~= map.cmd then close_map() end
    if not titles[cmd] then return end
    if not vim.api.nvim_win_is_valid(map.win) and not open_map(cmd, false) then return end
    local items = filter(map.items, text)
    local best = text ~= '' and best_match(items, text)
    vim.api.nvim_win_set_config(map.win, { height = map_height(items) })
    draw_map(vim.api.nvim_win_get_buf(map.win), items, best and best.row or map.current)
    vim.cmd.redraw()
end

-- show the matches while typing
vim.api.nvim_create_autocmd('CmdlineChanged', {
    pattern = ':',
    callback = function()
        if vim.startswith(vim.fn.getcmdline(), 'find ') then vim.fn.wildtrigger() end
        preview_map()
    end,
})

-- <CR> opens the selected match, the first one by default
vim.api.nvim_create_autocmd('CmdlineLeavePre', {
    pattern = ':',
    callback = function()
        local info = vim.fn.cmdcomplete_info()
        local match = info.pum_visible == 1 and info.matches[info.selected + 1]
        if vim.v.char == '\r' and match and vim.startswith(vim.fn.getcmdline(), 'find ') then
            vim.fn.setcmdline('find ' .. vim.fn.fnameescape(match))
        end
    end,
})

vim.api.nvim_create_autocmd('CmdlineLeave', {
    pattern = ':',
    callback = function()
        M.all = false
        if not map_focused() then close_map() end
    end,
})

-- grep
local function grep(pattern, all)
    if not pattern or pattern == '' then return end
    local args = { '--', vim.fn.shellescape(pattern) }
    if all then
        for _, name in ipairs(blacklist) do table.insert(args, 1, vim.fn.shellescape('--glob=!' .. name)) end
        table.insert(args, 1, '--no-ignore')
    end
    vim.cmd.grep {
        args = args,
        bang = true,
        magic = { file = false, bar = false }, -- keep `%`, `#` and `|` literal
        mods = { silent = true },
    }
    vim.cmd.copen()
end

function M.grep() vim.ui.input({ prompt = 'Grep: ' }, grep) end

-- also in the git-ignored files
function M.grep_all()
    vim.ui.input({ prompt = 'Grep all: ' }, function(pattern) grep(pattern, true) end)
end

function M.grep_word() grep(vim.fn.expand('<cword>')) end

return M
