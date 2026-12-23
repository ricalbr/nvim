-- minus: minimalist, transparent colorscheme, see doc/minus.txt

local p = {
    bright = '#ffffff', fg = '#b8b8b8', dim = '#808080', faint = '#666666',
    yellow = '#ffd84d', teal = '#66b2b2',
    red = '#f0413c', -- errors and git deletions
    add = '#3fbf7f', trail = '#a8525a', -- git additions and trailing spaces
}

local cache = vim.fn.stdpath('cache') .. '/minus.luac'

local off = {} -- disabled integrations
for name, enabled in pairs(vim.g.minus or {}) do
    if enabled == false then off[#off + 1] = name end
end
table.sort(off)

-- this file is not in lua/, `require` finds it only once the colorscheme is loaded
package.loaded.minus = {
    setup = function(opts)
        if opts then vim.g.minus = opts end
        vim.cmd.colorscheme('minus')
    end,
    lualine = not vim.list_contains(off, 'lualine') and function()
        local function mode(color)
            return {
                a = { fg = '#000000', bg = color, gui = 'bold' },
                b = { fg = p.fg, bg = 'NONE' },
                c = { fg = p.dim, bg = 'NONE' },
            }
        end
        return {
            normal = mode(p.fg), insert = mode(p.teal), visual = mode(p.yellow),
            replace = mode(p.bright), command = mode(p.dim), inactive = mode(p.faint),
        }
    end or nil,
}

vim.api.nvim_create_user_command('MinusCompile', function()
    os.remove(cache)
    vim.cmd.colorscheme('minus')
end, { desc = 'Rebuild the cache of the minus colorscheme' })

-- the cache is valid for one version of this file and one configuration
local key = vim.fn.getftime(debug.getinfo(1, 'S').source:sub(2)) .. ' ' .. table.concat(off, ' ')
local cached = loadfile(cache)
if cached and cached(key) then return end

local groups = {
    -- editor
    Normal = { fg = p.fg },
    NormalNC = {},
    NormalFloat = { fg = p.fg },
    FloatBorder = { fg = p.faint },
    FloatTitle = { fg = p.bright, bold = true },
    SignColumn = {},
    FoldColumn = { fg = p.faint },
    Folded = { fg = p.dim, bold = true, italic = true },
    EndOfBuffer = { fg = p.faint },
    NonText = { fg = p.faint },
    Whitespace = { fg = p.faint },
    SpecialKey = { fg = p.faint },
    Conceal = { fg = p.dim },
    LineNr = { fg = p.faint },
    CursorLineNr = { fg = p.yellow, bold = true },
    CursorLine = {},
    CursorColumn = { bold = true },
    ColorColumn = { fg = p.faint, reverse = true },
    WinSeparator = { fg = p.faint },
    WinBar = { fg = p.fg, bold = true },
    WinBarNC = { fg = p.dim },
    StatusLine = { fg = p.fg },
    StatusLineNC = { fg = p.dim },
    TabLine = { fg = p.dim },
    TabLineFill = {},
    TabLineSel = { fg = p.fg, bold = true, reverse = true },
    Visual = { fg = p.dim, reverse = true },
    Search = { fg = p.teal, reverse = true },
    CurSearch = { fg = p.yellow, bold = true, reverse = true },
    IncSearch = { link = 'CurSearch' },
    Substitute = { link = 'CurSearch' },
    MatchParen = { fg = p.yellow, bold = true },
    QuickFixLine = { fg = p.yellow, bold = true },
    Directory = { fg = p.teal, bold = true },
    Title = { fg = p.bright, bold = true },
    ErrorMsg = { fg = p.red, bold = true },
    WarningMsg = { fg = p.yellow },
    ModeMsg = { fg = p.fg, bold = true },
    MoreMsg = { fg = p.teal },
    OkMsg = { fg = p.teal },
    Question = { fg = p.teal },

    -- menus: `reverse` keeps the selection and the scrollbar visible without a background
    Pmenu = { fg = p.fg },
    PmenuSel = { fg = p.fg, bold = true, reverse = true },
    PmenuKind = { fg = p.dim, italic = true },
    PmenuExtra = { fg = p.dim },
    PmenuMatch = { fg = p.yellow, bold = true },
    PmenuMatchSel = { fg = p.yellow, bold = true, reverse = true },
    PmenuBorder = { link = 'FloatBorder' },
    PmenuSbar = {},
    PmenuThumb = { fg = p.faint, reverse = true },

    -- syntax
    Comment = { fg = p.dim, italic = true },
    Statement = { fg = p.bright, bold = true },
    Function = { fg = p.bright, bold = true, italic = true },
    Type = { fg = p.bright, italic = true },
    Identifier = { fg = p.fg },
    Constant = { fg = p.yellow },
    String = { fg = p.teal },
    PreProc = { fg = p.dim, bold = true },
    Special = { fg = p.fg, italic = true },
    SpecialChar = { fg = p.teal, bold = true },
    Operator = { fg = p.dim },
    Delimiter = { fg = p.dim },
    Todo = { fg = p.yellow, bold = true, reverse = true },
    Error = { fg = p.red, bold = true },
    Underlined = { fg = p.teal, underline = true },
    NvimInternalError = { link = 'Error' },

    -- spelling
    SpellBad = { sp = p.red, undercurl = true },
    SpellCap = { sp = p.dim, underdotted = true },
    SpellLocal = { link = 'SpellCap' },
    SpellRare = { link = 'SpellCap' },

    -- diagnostics: only the errors are underlined
    DiagnosticError = { fg = p.red, bold = true },
    DiagnosticWarn = { fg = p.yellow },
    DiagnosticInfo = { fg = p.teal },
    DiagnosticHint = { fg = p.dim },
    DiagnosticOk = { fg = p.fg },
    DiagnosticUnderlineError = { sp = p.red, undercurl = true },
    DiagnosticUnderlineWarn = {},
    DiagnosticUnderlineInfo = {},
    DiagnosticUnderlineHint = {},
    DiagnosticUnderlineOk = {},
    DiagnosticDeprecated = { strikethrough = true },

    -- diff
    Added = { fg = p.add },
    Changed = { fg = p.yellow },
    Removed = { fg = p.red },
    DiffAdd = { fg = p.add },
    DiffChange = { fg = p.yellow },
    DiffDelete = { fg = p.red },
    DiffText = { fg = p.yellow, bold = true, reverse = true },
    DiffTextAdd = { fg = p.add, bold = true, reverse = true },
}

local integrations = {
    treesitter = {
        ['@variable'] = { fg = p.fg },
        ['@variable.builtin'] = { fg = p.dim, italic = true },
        ['@variable.parameter'] = { fg = p.fg },
        ['@function.call'] = { fg = p.fg, bold = true },
        ['@function.method.call'] = { fg = p.fg, bold = true },
        ['@function.builtin'] = { fg = p.fg, bold = true, italic = true },
        ['@variable.member'] = { fg = p.bright },
        ['@property'] = { fg = p.bright },
        ['@constructor'] = { fg = p.bright, bold = true, italic = true },
        ['@constructor.lua'] = { fg = p.dim }, -- the braces of a table
        ['@type.builtin'] = { link = 'Type' },
        ['@attribute'] = { link = '@function.builtin' },
        ['@attribute.builtin'] = { link = '@function.builtin' },
        ['@string.documentation'] = { link = 'Comment' },
        ['@constant.builtin'] = { fg = p.yellow, italic = true },
        ['@module'] = { fg = p.fg },
        ['@punctuation.special'] = { fg = p.dim, bold = true },
        ['@tag'] = { fg = p.bright, bold = true },
        ['@tag.attribute'] = { fg = p.fg, italic = true },
        ['@tag.delimiter'] = { fg = p.dim },
        ['@markup'] = { fg = p.fg },
        ['@markup.heading.1'] = { fg = p.bright, bold = true, reverse = true },
        ['@markup.heading.3'] = { fg = p.fg, bold = true, italic = true },
        ['@markup.heading.1.delimiter.vimdoc'] = { fg = p.faint },
        ['@markup.heading.2.delimiter.vimdoc'] = { fg = p.faint },
        ['@markup.quote'] = { fg = p.dim, italic = true },
        ['@markup.raw'] = { fg = p.teal },
        ['@markup.list'] = { fg = p.yellow, bold = true },
    },
    lsp = {
        LspReferenceText = { bold = true, underline = true },
        LspSignatureActiveParameter = { fg = p.yellow, bold = true },
        LspInlayHint = { fg = p.faint, italic = true },
        LspCodeLens = { fg = p.faint, italic = true },
        -- treesitter knows better: calls or definitions, `new` and `delete` as keywords
        ['@lsp.type.function'] = {},
        ['@lsp.type.method'] = {},
        ['@lsp.type.variable'] = {},
        ['@lsp.type.operator'] = {},
    },
    blink = {
        BlinkCmpLabelMatch = { link = 'PmenuMatch' },
        BlinkCmpMenuBorder = { link = 'FloatBorder' },
        BlinkCmpDocBorder = { link = 'FloatBorder' },
        BlinkCmpDocSeparator = { link = 'FloatBorder' },
        BlinkCmpSignatureHelpBorder = { link = 'FloatBorder' },
        BlinkCmpLabelDeprecated = { fg = p.dim, strikethrough = true },
    },
    mini = {
        MiniDiffSignAdd = { fg = p.add },
        MiniDiffSignChange = { fg = p.yellow },
        MiniDiffSignDelete = { fg = p.red },
        MiniIndentscopeSymbol = { fg = p.faint },
        MiniJump = { fg = p.yellow, reverse = true },
        MiniStatuslineModeNormal = { fg = p.fg, bold = true, reverse = true },
        MiniStatuslineModeInsert = { fg = p.teal, bold = true, reverse = true },
        MiniStatuslineModeVisual = { fg = p.yellow, bold = true, reverse = true },
        MiniStatuslineModeReplace = { fg = p.bright, bold = true, reverse = true },
        MiniStatuslineModeCommand = { fg = p.dim, bold = true, reverse = true },
        MiniStatuslineModeOther = { fg = p.dim, bold = true, reverse = true },
    },
    mini_trailspace = {
        MiniTrailspace = { bg = p.trail },
    },
    gitsigns = {
        GitSignsAdd = { fg = p.add },
        GitSignsChange = { fg = p.yellow },
        GitSignsDelete = { fg = p.red },
    },
    telescope = {
        TelescopeNormal = { link = 'NormalFloat' },
        TelescopeBorder = { link = 'FloatBorder' },
        TelescopeTitle = { link = 'FloatTitle' },
        TelescopeSelection = { link = 'PmenuSel' },
        TelescopeMatching = { link = 'PmenuMatch' },
        TelescopePromptPrefix = { fg = p.yellow, bold = true },
    },
    nvim_tree = {
        NvimTreeFolderIcon = { fg = p.teal },
        NvimTreeIndentMarker = { fg = p.faint },
        NvimTreeOpenedFolderName = { fg = p.teal, bold = true, italic = true },
        NvimTreeWindowPicker = { fg = p.yellow, bold = true, reverse = true },
        NvimTreeGitNewIcon = { link = 'Added' },
        NvimTreeGitDirtyIcon = { link = 'Changed' },
        NvimTreeGitDeletedIcon = { link = 'Removed' },
    },
}
for name, hl in pairs(integrations) do
    if not vim.list_contains(off, name) then groups = vim.tbl_extend('error', groups, hl) end
end

-- compile everything to a flat list of calls
local code = {
    ('if ... ~= %q then return end'):format(key),
    'if vim.g.colors_name then vim.cmd.highlight("clear") end',
    'vim.o.background = "dark"',
    'vim.g.colors_name = "minus"',
    'local hi = vim.api.nvim_set_hl',
}
for name, hl in vim.spairs(groups) do
    code[#code + 1] = ('hi(0, %q, %s)'):format(name, vim.inspect(hl, { newline = '', indent = '' }))
end
code[#code + 1] = 'return true'

local compiled = assert(loadstring(table.concat(code, '\n'), '=minus'))
vim.fn.mkdir(vim.fn.stdpath('cache'), 'p')
local file = io.open(cache, 'wb') -- without a writable cache, compile at every start
if file then
    file:write(string.dump(compiled, true))
    file:close()
end
compiled(key)
