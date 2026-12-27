-- plugins: required once, right after the first screen is drawn

local function github(repo) return 'https://github.com/' .. repo end

vim.pack.add({
    github 'stevearc/oil.nvim',
    github 'echasnovski/mini.nvim',
    { src = github 'nvim-treesitter/nvim-treesitter', version = 'main' },
    github 'neovim/nvim-lspconfig',
    github 'saghen/blink.lib',
    github 'saghen/blink.cmp',
    github 'rafamadriz/friendly-snippets',
    github 'folke/todo-comments.nvim',
})

-- mini.nvim (load only used modules)
-- `an`/`in` are left to the built-in incremental selection
require('mini.ai').setup { mappings = { around_next = 'aa', inside_next = 'ii' } }
require('mini.jump').setup()
require('mini.pairs').setup()
require('mini.trailspace').setup()
require('mini.icons').setup()
require('mini.surround').setup()
require('mini.indentscope').setup {
    symbol = '│',
    draw = { delay = 30, animation = function() return 0 end },
}
require('mini.diff').setup {
    view = { style = 'sign', signs = { add = '▌', change = '▌', delete = '▸' } },
    mappings = { apply = 'ha', reset = 'hr' },
}
-- mini.snippets (comfortable Tab expand, Ctrl-j/k jump)
require('mini.snippets').setup {
    snippets = { require('mini.snippets').gen_loader.from_lang() },
    mappings = { expand = '', jump_next = '<C-j>', jump_prev = '<C-k>', stop = '<C-c>' },
    -- match only right after a word: by default, blank text matches all the snippets
    expand = { match = function(s) return MiniSnippets.default_match(s, { pattern_fuzzy = '%S*[%w_]' }) end },
}
vim.keymap.set('i', '<Tab>', function()
    local found = #MiniSnippets.expand { insert = false } > 0
    return found and '<Cmd>lua MiniSnippets.expand()<CR>' or '<Tab>'
end, { expr = true, desc = 'Expand the typed snippet, or indent' })

require('todo-comments').setup()
require 'plugins.oil'

-- LSP: the servers are system packages, see README.md

-- blink.cmp does not support `applyKind`: without this, pyright items have no documentation
vim.lsp.config('*', {
    capabilities = { textDocument = { completion = { completionList = { applyKindSupport = false } } } },
})
vim.lsp.config('rust_analyzer', { settings = { ['rust-analyzer'] = { check = { command = 'clippy' } } } })
-- as a table: the default `cmd` is a function, an error at every file if the server is not installed
vim.lsp.config('jsonls', { cmd = { 'vscode-json-language-server', '--stdio' } })
vim.lsp.config('yamlls', { cmd = { 'yaml-language-server', '--stdio' } })
vim.lsp.enable {
    'lua_ls', 'pyright', 'ruff', 'clangd', 'tinymist', 'rust_analyzer', 'texlab', 'harper_ls', 'jsonls', 'yamlls',
}

-- diagnostics: only a marker in the sign column, `<Leader>k` shows the message
vim.diagnostic.config {
    severity_sort = true,
    signs = {
        text = { '●', '●', '●', '●' }, -- error, warning, info, hint: told apart by color
        priority = 200, -- above mini.diff (199), they share one column
    },
}

-- paths inside quotes, from the working directory: "data/file.csv"
-- the `path` source handles the ones starting with `/`, `~/`, `./` and `../`
local function complete_path(findstart, base)
    if findstart == 1 then
        local before = vim.api.nvim_get_current_line():sub(1, vim.api.nvim_win_get_cursor(0)[2])
        local path = before:match([[["']([^"']*)$]])
        if not path or path:match('^[/~.$]') or before:match('^%s*#%s*include') then return -3 end
        return #before - #path
    end
    return vim.tbl_map(function(path)
        return { word = path, abbr = path:match('[^/]+/?$') }
    end, vim.fn.getcompletion(base, 'file'))
end

-- folder and file icons for the completed paths
local function set_path_kind(_, items)
    local kind = vim.lsp.protocol.CompletionItemKind
    for _, item in ipairs(items) do
        item.kind = vim.endswith(item.label, '/') and kind.Folder or kind.File
    end
    return items
end

-- no snippets for members (`.`, `::`, `->`), paths and strings
local function allow_snippets(ctx)
    local col = ctx.bounds.start_col - 1
    return not ctx.line:sub(col, col):match('[.:>/"\']')
end

-- prose: <CR> is a new line, unless an item was selected with <Tab>
local function preselect() return not vim.list_contains(vim.g.prose, vim.bo.filetype) end

-- blink.cmp (lazy on first insert mode)
vim.api.nvim_create_autocmd('InsertEnter', {
    once = true,
    callback = function()
        -- compile the rust matcher if missing, e.g. after an update (lua is used meanwhile)
        require('blink.cmp').build()
        require('blink.cmp').setup({
            keymap = {
                preset = 'default',
                ['<C-space>'] = { 'show', 'hide' },
                -- toggle the documentation of the selected item, or the signature help without menu
                ['<M-d>'] = { 'show_documentation', 'hide_documentation', 'show_signature', 'hide_signature' },
                ['<C-k>'] = false, -- mini.snippets: previous placeholder
                ['<C-e>'] = { 'hide', 'fallback' },
                ['<CR>'] = { 'accept', 'fallback' },
                -- Tab handled by mini.snippets for expansion; completion menu only
                ['<Tab>'] = { 'select_next', 'fallback' },
                ['<S-Tab>'] = { 'select_prev', 'fallback' },
                ['<C-p>'] = { 'select_prev', 'fallback' },
                ['<C-n>'] = { 'select_next', 'fallback' },
                ['<C-b>'] = { 'scroll_documentation_up', 'fallback' },
                ['<C-f>'] = { 'scroll_documentation_down', 'fallback' },
            },
            appearance = { nerd_font_variant = 'mono' },
            snippets = { preset = 'mini_snippets' }, -- same placeholder keys for all the snippets
            completion = {
                list = { selection = { preselect = preselect } },
                documentation = { auto_show = false, window = { border = 'rounded' } },
                menu = {
                    border = 'rounded',
                    draw = { columns = { { 'kind_icon' }, { 'label', 'label_description', gap = 1 }, { 'kind' } } },
                },
            },
            sources = {
                default = { 'lsp', 'path', 'quoted_path', 'snippets', 'buffer' },
                providers = {
                    quoted_path = {
                        module = 'blink.cmp.sources.complete_func',
                        score_offset = 3,
                        opts = { complete_func = function() return complete_path end },
                        override = { get_trigger_characters = function() return { '/' } end },
                        transform_items = set_path_kind,
                    },
                    snippets = { should_show_items = allow_snippets },
                },
            },
            signature = { enabled = true, trigger = { enabled = false }, window = { border = 'rounded' } },
            cmdline = { enabled = false }, -- use the built-in one, see find.lua
            fuzzy = { implementation = 'prefer_rust' },
        })
    end,
})
