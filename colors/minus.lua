-- minus: minimalist, transparent colorscheme, see doc/minus.txt

-- in code, glow is for strings, yellow for punctuation and (bold) constants: the rest is told apart by weight and slant:
-- bold for what acts, bold italic for what is defined, italic for what is given, regular for the data
local palettes = {
    dark = {
        -- greys and glow of monoglow.nvim
        bright = '#ffffff',
        fg = '#dddddd',
        dim = '#cccccc',
        faint = '#aaaaaa',
        comment = '#585858',
        inverse = '#000000', -- text over a color
        glow = '#1bfd9c',
        yellow = '#ffd84d',
        red = '#f0413c',     -- errors and git deletions
        add = '#3fbf7f',     -- git additions
        trail = '#a8525a',   -- trailing spaces
    },
    light = {
        bright = '#000000',
        fg = '#262626',
        dim = '#3a3a3a',
        faint = '#6a6a6a',
        comment = '#949494',
        inverse = '#ffffff',
        glow = '#007a4d',
        yellow = '#8f6000',
        red = '#c4201b',
        add = '#2f8a5b',
        trail = '#f0b0b4',
    },
}
local p = palettes[vim.o.background] -- neovim reloads the colorscheme when 'background' changes

local cache = vim.fn.stdpath('cache') .. '/minus-%s.luac' -- one for each background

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
        local p = palettes[vim.o.background] -- lualine may keep this function after a change of 'background'
        local function mode(color)
            return {
                a = { fg = p.inverse, bg = color, gui = 'bold' },
                b = { fg = p.fg, bg = 'NONE' },
                c = { fg = p.dim, bg = 'NONE' },
            }
        end
        return {
            normal = mode(p.fg),
            insert = mode(p.glow),
            visual = mode(p.yellow),
            replace = mode(p.bright),
            command = mode(p.dim),
            inactive = mode(p.faint),
        }
    end or nil,
}

vim.api.nvim_create_user_command('MinusCompile', function()
    for background in pairs(palettes) do os.remove(cache:format(background)) end
    vim.cmd.colorscheme('minus')
end, { desc = 'Rebuild the cache of the minus colorscheme' })

-- the cache is valid for one version of this file and one configuration
local key = vim.fn.getftime(debug.getinfo(1, 'S').source:sub(2)) .. ' ' .. table.concat(off, ' ')
local path = cache:format(vim.o.background)
local cached = loadfile(path)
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
    Cursor = { fg = p.inverse, bg = p.glow }, -- used only if 'guicursor' names it
    lCursor = { link = 'Cursor' },
    TermCursorNC = { reverse = true },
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
    Search = { fg = p.glow, reverse = true },
    CurSearch = { fg = p.yellow, bold = true, reverse = true },
    IncSearch = { link = 'CurSearch' },
    Substitute = { link = 'CurSearch' },
    MatchParen = { fg = p.yellow, bold = true, reverse = true }, -- the brackets are yellow too
    QuickFixLine = { fg = p.yellow, bold = true },
    Directory = { fg = p.glow, bold = true },
    Title = { fg = p.bright, bold = true },
    ErrorMsg = { fg = p.red, bold = true },
    WarningMsg = { fg = p.yellow },
    MsgArea = { fg = p.fg },
    ModeMsg = { fg = p.fg, bold = true },
    MoreMsg = { fg = p.glow },
    OkMsg = { fg = p.glow },
    Question = { fg = p.glow },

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
    Comment = { fg = p.comment, italic = true },
    Statement = { fg = p.dim, bold = true },
    Function = { fg = p.bright, bold = true, italic = true },
    Type = { fg = p.fg, bold = true, italic = true },
    Identifier = { fg = p.fg },
    Constant = { fg = p.yellow, bold = true },
    String = { fg = p.glow },
    PreProc = { fg = p.dim, bold = true },
    Special = { fg = p.fg, italic = true },
    SpecialChar = { fg = p.glow, bold = true },
    Operator = { fg = p.fg, bold = true },
    Delimiter = { fg = p.yellow },
    Todo = { fg = p.yellow, bold = true, reverse = true },
    Error = { fg = p.red, bold = true },
    Underlined = { fg = p.glow, underline = true },
    NvimInternalError = { link = 'Error' },

    -- spelling
    SpellBad = { sp = p.red, undercurl = true },
    SpellCap = { sp = p.dim, underdotted = true },
    SpellLocal = { link = 'SpellCap' },
    SpellRare = { link = 'SpellCap' },

    -- diagnostics: only the errors are underlined
    DiagnosticError = { fg = p.red, bold = true },
    DiagnosticWarn = { fg = p.yellow },
    DiagnosticInfo = { fg = p.glow },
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

-- a string is a list of groups linked to its key
local integrations = {
    treesitter = {
        ['@variable'] = { fg = p.fg },
        ['@variable.builtin'] = { fg = p.dim, italic = true },
        ['@variable.parameter'] = { fg = p.fg, italic = true },
        ['@function.call'] = { fg = p.bright, bold = true },
        ['@function.method.call'] = { fg = p.bright, bold = true },
        ['@function.builtin'] = { fg = p.bright, italic = true, nocombine = true }, -- not the bold of the calls
        ['@constructor'] = { link = 'Type' },
        ['@constructor.lua'] = { fg = p.yellow },                                   -- the braces of a table
        ['@type.builtin'] = { fg = p.dim, bold = true, italic = true },
        ['@attribute'] = { link = '@function.builtin' },
        ['@attribute.builtin'] = { link = '@function.builtin' },
        ['@string.documentation'] = { fg = p.faint, italic = true },
        ['@constant.builtin'] = { fg = p.yellow, bold = true, italic = true },
        ['@module'] = { fg = p.fg },
        ['@punctuation.special'] = { fg = p.yellow, bold = true },
        ['@tag'] = { fg = p.bright, bold = true },
        ['@tag.attribute'] = { fg = p.fg, italic = true },
        ['@tag.delimiter'] = { fg = p.yellow },
        ['@markup'] = { fg = p.fg },
        ['@markup.strong'] = { fg = p.bright, bold = true },
        ['@markup.heading.1'] = { fg = p.bright, bold = true, reverse = true },
        ['@markup.heading.3'] = { fg = p.fg, bold = true, italic = true },
        ['@markup.heading.4'] = { fg = p.dim, bold = true, italic = true },
        ['@markup.heading.5'] = { fg = p.dim, italic = true },
        ['@markup.heading.6'] = { fg = p.faint, italic = true },
        ['@markup.heading.1.delimiter.vimdoc'] = { fg = p.faint },
        ['@markup.heading.2.delimiter.vimdoc'] = { fg = p.faint },
        ['@markup.quote'] = { fg = p.dim, italic = true },
        ['@markup.raw'] = { fg = p.glow },
        ['@markup.list'] = { fg = p.yellow, bold = true },
        ['@markup.list.checked'] = { link = 'Added' },
        -- captures of the queries written before neovim 0.10
        ['@method.call'] = { link = '@function.call' },
        ['@parameter'] = { link = '@variable.parameter' },
        ['@text.emphasis'] = { italic = true },
        ['@text.literal'] = { link = '@markup.raw' },
        ['@text.strike'] = { strikethrough = true },
        ['@text.strong'] = { link = '@markup.strong' },
        Constant = '@float @symbol',
        ErrorMsg = '@text.danger',
        Function = '@method',
        Identifier = '@field @namespace',
        MoreMsg = '@text.note',
        PreProc = '@define @include @macro @preproc',
        Special = '@debug',
        Statement = '@conditional @exception @repeat @storageclass',
        Title = '@text.title',
        Todo = '@text.todo',
        Type = '@structure',
        Underlined = '@text.reference @text.underline @text.uri',
        WarningMsg = '@text.warning',
    },
    syntax = { -- filetypes without treesitter
        ['@markup.heading.1'] = 'markdownH1',
        ['@markup.heading.3'] = 'markdownH3',
        ['@markup.heading.4'] = 'markdownH4',
        ['@markup.heading.5'] = 'markdownH5',
        ['@markup.heading.6'] = 'markdownH6',
        Added = 'diffAdded gitcommitSelectedFile',
        Changed = 'diffChanged gitcommitDiscardedFile gitcommitUnmergedFile',
        Comment = 'gitcommitComment gitcommitDiscarded gitcommitSelected gitcommitUntracked',
        Constant = 'gitcommitBranch',
        ErrorMsg = 'gitcommitOverflow',
        PmenuKind = 'gitcommitDiscardedType gitcommitSelectedType gitcommitUnmergedType',
        PreProc = 'diffLine',
        Removed = 'diffRemoved',
        String = 'gitcommitSummary gitcommitUntrackedFile',
        Title = 'diffFile gitcommitHeader markdownH2',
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
        MiniStatuslineModeInsert = { fg = p.glow, bold = true, reverse = true },
        MiniStatuslineModeVisual = { fg = p.yellow, bold = true, reverse = true },
        MiniStatuslineModeReplace = { fg = p.bright, bold = true, reverse = true },
        MiniStatuslineModeCommand = { fg = p.dim, bold = true, reverse = true },
        MiniStatuslineModeOther = { fg = p.dim, bold = true, reverse = true },
        MiniAnimateCursor = { reverse = true, nocombine = true },
        MiniCursorword = { underline = true },
        MiniCursorwordCurrent = { underline = true },
        MiniHipatternsFixme = { fg = p.red, bold = true, reverse = true },
        MiniHipatternsHack = { fg = p.yellow, bold = true, reverse = true },
        MiniHipatternsNote = { fg = p.dim, bold = true, reverse = true },
        MiniHipatternsTodo = { fg = p.glow, bold = true, reverse = true },
        MiniIconsAzure = { fg = p.dim },
        MiniIconsBlue = { fg = p.fg },
        MiniIconsCyan = { fg = p.glow },
        MiniIconsGreen = { fg = p.add },
        MiniIconsGrey = { fg = p.faint },
        MiniIconsOrange = { fg = p.yellow },
        MiniIconsPurple = { fg = p.bright },
        MiniIconsRed = { fg = p.red },
        MiniIconsYellow = { fg = p.yellow },
        MiniPickCursor = { blend = 100, nocombine = true },
        MiniSnippetsCurrent = { sp = p.yellow, underdouble = true },
        MiniSnippetsCurrentReplace = { sp = p.red, underdouble = true },
        MiniSnippetsFinal = { sp = p.glow, underdouble = true },
        MiniSnippetsUnvisited = { sp = p.dim, underdouble = true },
        MiniSnippetsVisited = { sp = p.faint, underdouble = true },
        MiniTestEmphasis = { bold = true },
        MiniTestFail = { fg = p.red, bold = true },
        MiniTestPass = { fg = p.add, bold = true },
        Added = 'MiniDepsChangeAdded MiniDepsTitleUpdate',
        Changed = 'MiniDepsTitleSame MiniTablineModifiedHidden',
        Comment = 'MiniDepsPlaceholder MiniStarterFooter MiniStarterInactive',
        CurSearch = 'MiniJump2dSpot MiniJump2dSpotUnique MiniOperatorsExchangeFrom MiniTablineModifiedCurrent',
        CursorLineNr = 'MiniMapSymbolLine MiniMapSymbolView MiniTablineModifiedVisible',
        DiagnosticError = 'MiniClueNextKeyWithPostkeys MiniIndentscopeSymbolOff',
        DiagnosticHint = 'MiniDepsHint',
        DiagnosticInfo = 'MiniDepsInfo MiniPickHeader',
        DiagnosticWarn = [[MiniClueDescGroup MiniCompletionInfoBorderOutdated MiniDepsMsgBreaking
            MiniFilesBorderModified MiniPickBorderBusy]],
        Directory = 'MiniFilesDirectory MiniPickIconDirectory',
        FloatBorder = 'MiniClueBorder MiniClueSeparator MiniFilesBorder MiniNotifyBorder MiniPickBorder',
        FloatTitle = 'MiniClueTitle MiniFilesTitleFocused MiniNotifyTitle MiniPickBorderText',
        LspSignatureActiveParameter = 'MiniCompletionActiveParameter',
        NonText = 'MiniJump2dDim MiniMapNormal MiniMapSymbolCount MiniStarterItemBullet',
        NormalFloat = [[MiniAnimateNormalFloat MiniClueDescSingle MiniFilesFile MiniFilesNormal MiniNotifyLspProgress
            MiniNotifyNormal MiniPickIconFile MiniPickNormal MiniStarterCurrent]],
        PmenuExtra = 'MiniFilesTitle',
        PmenuMatch = [[MiniClueNextKey MiniPickMatchRanges MiniPickPrompt MiniPickPromptCaret MiniPickPromptPrefix
            MiniStarterItemPrefix]],
        PmenuSel = 'MiniFilesCursorLine MiniPickMatchCurrent',
        QuickFixLine = 'MiniPickPreviewLine',
        Removed = 'MiniDepsChangeRemoved MiniDepsTitleError',
        Search = 'MiniJump2dSpotAhead MiniPickPreviewRegion MiniTablineTabpagesection',
        StatusLine = 'MiniStatuslineDevinfo MiniStatuslineFileinfo MiniStatuslineFilename',
        String = 'MiniStarterQuery',
        TabLine = 'MiniTablineHidden MiniTablineTrunc',
        TabLineFill = 'MiniTablineFill',
        TabLineSel = 'MiniTablineCurrent',
        Title = 'MiniDepsTitle MiniStarterHeader MiniStarterSection',
        Visual = 'MiniPickMatchMarked',
        WinBar = 'MiniTablineVisible',
    },
    mini_trailspace = {
        MiniTrailspace = { bg = p.trail },
    },
    gitsigns = {
        GitSignsAdd = { fg = p.add },
        GitSignsChange = { fg = p.yellow },
        GitSignsDelete = { fg = p.red },
        GitSignsUntracked = { fg = p.dim },
        Added = 'GitSignsAddInline GitSignsAddLn',
        Changed = 'GitSignsChangeInline GitSignsChangeLn',
        Removed = 'GitSignsDeleteInline GitSignsDeleteLn',
        PmenuExtra = 'GitSignsUntrackedInline GitSignsUntrackedLn',
    },
    telescope = {
        TelescopeNormal = { link = 'NormalFloat' },
        TelescopeBorder = { link = 'FloatBorder' },
        TelescopeTitle = { link = 'FloatTitle' },
        TelescopeSelection = { link = 'PmenuSel' },
        TelescopeMultiSelection = { link = 'Visual' },
        TelescopeMatching = { link = 'PmenuMatch' },
        TelescopePromptPrefix = { fg = p.yellow, bold = true },
    },
    nvim_tree = {
        NvimTreeFolderIcon = { fg = p.glow },
        NvimTreeIndentMarker = { fg = p.faint },
        NvimTreeOpenedFolderName = { fg = p.glow, bold = true, italic = true },
        NvimTreeWindowPicker = { fg = p.yellow, bold = true, reverse = true },
        NvimTreeGitNewIcon = { link = 'Added' },
        NvimTreeGitDirtyIcon = { link = 'Changed' },
        NvimTreeGitDeletedIcon = { link = 'Removed' },
        Added = 'NvimTreeGitNew NvimTreeGitStaged',
        Changed = 'NvimTreeGitDirty NvimTreeGitRenamed',
        DiagnosticError = 'NvimTreeGitMerge',
        Removed = 'NvimTreeGitDeleted',
        Special = 'NvimTreeImageFile NvimTreeSymlink',
        Title = 'NvimTreeExecFile NvimTreeOpenedFile NvimTreeRootFolder',
        Underlined = 'NvimTreeSpecialFile',
    },
    barbar = {
        Changed = 'BufferInactiveMod',
        CurSearch = 'BufferCurrentMod',
        CursorLineNr = 'BufferVisibleMod',
        Search = 'BufferCurrentTarget BufferInactiveTarget BufferTabpages BufferVisibleTarget',
        TabLine = 'BufferInactive BufferInactiveIcon BufferInactiveIndex BufferInactiveSign',
        TabLineFill = 'BufferOffset BufferTabpageFill',
        TabLineSel = 'BufferCurrent BufferCurrentIcon BufferCurrentIndex BufferCurrentSign',
        WinBar = 'BufferVisible BufferVisibleIcon BufferVisibleIndex BufferVisibleSign',
    },
    beacon = { Cursor = 'Beacon' },
    bqf = {
        DiagnosticInfo = 'BqfSign',
        FloatTitle = 'BqfPreviewTitle',
        NormalFloat = 'BqfPreviewFloat',
    },
    bufferline = {
        TabLine = 'BufferLineBuffer BufferLineCloseButton BufferLineTab',
        TabLineFill = 'BufferLineFill',
        TabLineSel = 'BufferLineBufferSelected BufferLineCloseButtonSelected BufferLineTabSelected',
        WinBar = 'BufferLineBufferVisible BufferLineCloseButtonVisible',
    },
    cmp = {
        CmpItemAbbrDeprecated = { fg = p.dim, strikethrough = true },
        Pmenu = 'CmpItemAbbr',
        PmenuExtra = 'CmpItemMenu',
        PmenuKind = [[CmpItemKind CmpItemKindClass CmpItemKindColor CmpItemKindConstant CmpItemKindConstructor
            CmpItemKindEnum CmpItemKindEnumMember CmpItemKindEvent CmpItemKindField CmpItemKindFile CmpItemKindFolder
            CmpItemKindFunction CmpItemKindInterface CmpItemKindKeyword CmpItemKindMethod CmpItemKindModule
            CmpItemKindOperator CmpItemKindProperty CmpItemKindReference CmpItemKindSnippet CmpItemKindStruct
            CmpItemKindText CmpItemKindTypeParameter CmpItemKindUnit CmpItemKindValue CmpItemKindVariable]],
        PmenuMatch = 'CmpItemAbbrMatch CmpItemAbbrMatchFuzzy',
    },
    coc = {
        Comment = 'CocDisabled CocFadeOut',
        LspCodeLens = 'CocCodeLens',
        MoreMsg = 'CocNotificationProgress',
        NonText = 'CocPumVirtualText',
        PmenuMatch = 'CocSearch',
        PmenuSel = 'CocMenuSel',
        Underlined = 'CocMarkdownLink',
        Visual = 'CocSelectedText',
    },
    dap_ui = {
        Comment = 'DapUIBreakpointsDisabledLine',
        CursorLineNr = 'DapUIBreakpointsCurrentLine DapUIModifiedValue DapUIStoppedThread',
        DiagnosticError = 'DapUIWatchesEmpty DapUIWatchesError',
        DiagnosticInfo = 'DapUIBreakpointsInfo',
        Directory = 'DapUIBreakpointsPath DapUISource',
        FloatBorder = 'DapUIDecoration DapUIFloatBorder',
        LineNr = 'DapUILineNumber',
        String = 'DapUIThread DapUIWatchesValue',
        Title = 'DapUIScope',
        Type = 'DapUIType',
    },
    dashboard = {
        Comment = 'DashboardFooter',
        Normal = 'DashboardCenter',
        PmenuMatch = 'DashboardShortCut',
        Title = 'DashboardHeader',
    },
    fzf_lua = {
        FzfLuaBackdrop = { bg = '#000000' }, -- dims what is behind
        CursorLineNr = 'FzfLuaBufFlagCur FzfLuaTabMarker',
        FloatTitle = 'FzfLuaTitle',
        LineNr = 'FzfLuaBufNr FzfLuaPathColNr FzfLuaPathLineNr',
        PmenuExtra = 'FzfLuaHeaderText',
        PmenuMatch = 'FzfLuaHeaderBind FzfLuaLivePrompt FzfLuaLiveSym',
        Special = 'FzfLuaBufFlagAlt',
        Title = 'FzfLuaTabTitle',
    },
    helpview = {
        ['@markup.heading.1'] = 'HelpviewHeading1',
        ['@markup.heading.3'] = 'HelpviewHeading3',
        ['@markup.heading.4'] = 'HelpviewHeading4',
        CursorLine = 'HelpviewCode HelpviewCodeLanguage HelpviewInlineCode', -- nothing: no background
        Title = 'HelpviewHeading2 HelpviewTaglink HelpviewTitle',
        Underlined = 'HelpviewMentionlink HelpviewOptionlink',
    },
    hop = {
        CurSearch = 'HopNextKey HopNextKey1',
        NonText = 'HopUnmatched',
        Search = 'HopNextKey2 HopPreview',
    },
    hydra = {
        HydraAmaranth = { fg = p.yellow, bold = true },
        HydraBlue = { fg = p.fg, bold = true },
        HydraPink = { fg = p.bright, bold = true },
        HydraRed = { fg = p.red, bold = true },
        HydraTeal = { fg = p.glow, bold = true },
        NormalFloat = 'HydraHint',
    },
    indent_blankline = {
        IndentBlanklineChar = { fg = p.faint, nocombine = true },
        IndentBlanklineContextChar = { fg = p.yellow, nocombine = true },
        IndentBlanklineContextStart = { sp = p.yellow, underline = true, nocombine = true },
        NonText = [[IndentBlanklineIndent1 IndentBlanklineIndent2 IndentBlanklineIndent3 IndentBlanklineIndent4
            IndentBlanklineIndent5 IndentBlanklineIndent6 IndentBlanklineIndent7 IndentBlanklineIndent8]],
    },
    lazy = {
        Comment = 'LazyDimmed',
        TabLine = 'LazyButton',
        TabLineSel = 'LazyButtonActive LazyH1',
    },
    leap = {
        LeapMatch = { fg = p.glow, bold = true, underline = true, nocombine = true },
        Comment = 'LeapBackdrop',
        CurSearch = 'LeapLabel',
        Search = 'LeapLabelSelected',
    },
    lspsaga = {
        DiagnosticInfo = 'FinderSpinner',
        FloatBorder = [[FinderSpinnerBorder LSOutlinePreviewBorder LspSagaAutoPreview LspSagaCodeActionBorder
            LspSagaDefPreviewBorder LspSagaDiagnosticBorder LspSagaHoverBorder LspSagaLspFinderBorder
            LspSagaRenameBorder LspSagaSignatureHelpBorder]],
        FloatTitle = [[Definitions FinderSpinnerTitle LspSagaBorderTitle LspSagaCodeActionTitle
            LspSagaDiagnosticHeader References]],
        NonText = 'FinderVirtText LspSagaDiagnosticSource',
        NormalFloat = 'LspSagaCodeActionContent TargetFileName',
        PmenuKind = 'DefinitionsIcon ReferencesIcon',
        PmenuMatch = 'FinderParam LspSagaFinderSelection',
    },
    markview = {
        Added = 'MarkviewPalette4 MarkviewPalette4Fg MarkviewPalette4Sign',
        Changed = [[MarkviewPalette2 MarkviewPalette2Fg MarkviewPalette2Sign
            MarkviewPalette3 MarkviewPalette3Fg MarkviewPalette3Sign]],
        CursorLine = [[MarkviewPalette0Bg MarkviewPalette1Bg MarkviewPalette2Bg MarkviewPalette3Bg
            MarkviewPalette4Bg MarkviewPalette5Bg MarkviewPalette6Bg MarkviewPalette7Bg]], -- nothing: no background
        Identifier = 'MarkviewPalette6 MarkviewPalette6Fg MarkviewPalette6Sign',
        NonText = 'MarkviewPalette0 MarkviewPalette0Fg MarkviewPalette0Sign',
        PmenuExtra = 'MarkviewPalette7 MarkviewPalette7Fg MarkviewPalette7Sign',
        Removed = 'MarkviewPalette1 MarkviewPalette1Fg MarkviewPalette1Sign',
        String = 'MarkviewPalette5 MarkviewPalette5Fg MarkviewPalette5Sign',
    },
    mason = {
        Comment = 'MasonMuted',
        ErrorMsg = 'MasonError',
        MoreMsg = 'MasonHighlight MasonHighlightSecondary',
        Search = 'MasonHighlightBlock MasonHighlightBlockBold',
        TabLine = 'MasonMutedBlock MasonMutedBlockBold',
        TabLineSel = [[MasonHeader MasonHeaderSecondary MasonHighlightBlockBoldSecondary
            MasonHighlightBlockSecondary]],
        Title = 'MasonHeading',
        Underlined = 'MasonLink',
    },
    neo_tree = {
        Added = 'NeoTreeGitAdded',
        Changed = 'NeoTreeGitModified NeoTreeGitUnstaged NeoTreeModified',
        DiagnosticError = 'NeoTreeGitConflict',
        NonText = [[NeoTreeDimText NeoTreeFadeText1 NeoTreeFadeText2 NeoTreeMessage NeoTreeTabSeparatorActive
            NeoTreeTabSeparatorInactive]],
        PmenuExtra = 'NeoTreeDotfile NeoTreeGitUntracked',
        Removed = 'NeoTreeGitDeleted',
        TabLine = 'NeoTreeTabInactive',
        Title = 'NeoTreeRootName',
    },
    neogit = {
        DiagnosticError = 'NeogitNotificationError',
        DiagnosticInfo = 'NeogitNotificationInfo',
        DiagnosticWarn = 'NeogitNotificationWarning',
        DiffAdd = 'NeogitDiffAdd NeogitDiffAddHighlight',
        DiffDelete = 'NeogitDiffDelete NeogitDiffDeleteHighlight',
        FoldColumn = 'NeogitFold',
        PreProc = 'NeogitHunkHeader',
        Title = 'NeogitCommitViewHeader NeogitHunkHeaderHighlight',
    },
    noice = {
        DiagnosticWarn = 'NoiceConfirmBorder',
        FloatBorder = 'NoiceCmdlinePopupBorder',
    },
    notify = {
        DiagnosticError = 'NotifyERRORBorder NotifyERRORIcon NotifyERRORTitle',
        DiagnosticHint = 'NotifyDEBUGBorder NotifyDEBUGIcon NotifyDEBUGTitle',
        DiagnosticInfo = 'NotifyINFOBorder NotifyINFOIcon NotifyINFOTitle',
        DiagnosticWarn = 'NotifyWARNBorder NotifyWARNIcon NotifyWARNTitle',
        NonText = 'NotifyTRACEBorder NotifyTRACEIcon NotifyTRACETitle',
    },
    outline = {
        CursorLineNr = 'OutlineFoldPrefix',
        NonText = 'OutlineDetail OutlineIndentEvn OutlineIndentOdd',
    },
    pounce = {
        CurSearch = 'PounceAcceptBest',
        Search = 'PounceAccept',
        TabLineSel = 'PounceMatch',
        Visual = 'PounceGap',
    },
    rainbow_delimiters = {
        RainbowDelimiterBlue = { fg = p.fg },
        RainbowDelimiterCyan = { fg = p.glow },
        RainbowDelimiterGreen = { fg = p.add },
        RainbowDelimiterOrange = { fg = p.faint },
        RainbowDelimiterRed = { fg = p.red },
        RainbowDelimiterViolet = { fg = p.bright, bold = true },
        RainbowDelimiterYellow = { fg = p.yellow },
    },
    render_markdown = {
        ['@markup.heading.1'] = 'RenderMarkdownH1',
        ['@markup.heading.3'] = 'RenderMarkdownH3',
        ['@markup.heading.4'] = 'RenderMarkdownH4',
        ['@markup.heading.5'] = 'RenderMarkdownH5',
        ['@markup.heading.6'] = 'RenderMarkdownH6',
        ['@markup.list'] = 'RenderMarkdownBullet RenderMarkdownUnchecked',
        Added = 'RenderMarkdownChecked',
        CursorLine = [[RenderMarkdownCode RenderMarkdownCodeInline RenderMarkdownH1Bg RenderMarkdownH2Bg
            RenderMarkdownH3Bg RenderMarkdownH4Bg RenderMarkdownH5Bg RenderMarkdownH6Bg]], -- nothing: no background
        NonText = 'RenderMarkdownDash',
        Title = 'RenderMarkdownH2',
        Todo = 'RenderMarkdownTodo',
    },
    sneak = {
        CurSearch = 'SneakLabel',
        Search = 'Sneak',
        Visual = 'SneakScope',
    },
    trouble = {
        CursorLineNr = 'TroubleCount TroubleFoldIcon',
        DiagnosticError = 'TroubleSignError',
        DiagnosticHint = 'TroubleSignHint',
        DiagnosticInfo = 'TroubleSignInformation TroubleSignOther',
        DiagnosticWarn = 'TroubleSignWarning',
        NonText = 'TroubleIndent TroubleLocation',
        Normal = 'TroubleText TroubleTextError TroubleTextHint TroubleTextInformation TroubleTextWarning',
    },
    which_key = {
        Comment = 'WhichKeyValue',
        FloatBorder = 'WhichKeyBorder WhichKeySeparator',
        NormalFloat = 'WhichKeyDesc WhichKeyFloat',
        PmenuMatch = 'WhichKey',
        Title = 'WhichKeyGroup',
    },
}
local function add(name, hl)
    assert(not groups[name], name)
    groups[name] = hl
end
for integration, highlights in pairs(integrations) do
    for key, hl in pairs(vim.list_contains(off, integration) and {} or highlights) do
        if type(hl) == 'string' then
            for name in hl:gmatch('%S+') do add(name, { link = key }) end
        else
            add(key, hl)
        end
    end
end

-- compile everything to a flat list of calls
local code = {
    ('if ... ~= %q then return end'):format(key),
    'if vim.g.colors_name then vim.cmd.highlight("clear") end',
    'vim.g.colors_name = "minus"',
    'local hi = vim.api.nvim_set_hl',
}
for name, hl in vim.spairs(groups) do
    code[#code + 1] = ('hi(0, %q, %s)'):format(name, vim.inspect(hl, { newline = '', indent = '' }))
end
code[#code + 1] = 'return true'

local compiled = assert(loadstring(table.concat(code, '\n'), '=minus'))
vim.fn.mkdir(vim.fn.stdpath('cache'), 'p')
local file = io.open(path, 'wb') -- without a writable cache, compile at every start
if file then
    file:write(string.dump(compiled, true))
    file:close()
end
compiled(key)
