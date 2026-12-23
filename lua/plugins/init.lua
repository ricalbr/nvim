-- plugins: required once, right after the first screen is drawn

vim.pack.add({
    { src = 'https://github.com/stevearc/oil.nvim' },
    { src = 'https://github.com/echasnovski/mini.nvim' },
    { src = 'https://github.com/nvim-treesitter/nvim-treesitter', version = 'main' },
    { src = 'https://github.com/neovim/nvim-lspconfig' },
    { src = 'https://github.com/mason-org/mason.nvim' },
    { src = 'https://github.com/saghen/blink.lib' },
    { src = 'https://github.com/saghen/blink.cmp' },
    { src = 'https://github.com/rafamadriz/friendly-snippets' },
    { src = 'https://github.com/CRAG666/code_runner.nvim' },
})

-- mini.nvim (load only used modules)
-- `an`/`in` are left to the built-in incremental selection
require('mini.ai').setup { mappings = { around_next = 'aN', inside_next = 'iN' } }
require('mini.align').setup()
require('mini.jump').setup()
require('mini.pairs').setup()
require('mini.trailspace').setup()
require('mini.icons').setup()
require('mini.indentscope').setup {
    symbol = '│', draw = { delay = 30, animation = function() return 0 end }, }
require('mini.diff').setup {
    view = { style = 'sign', signs = { add = '▌', change = '▌', delete = '▸' } },
    mappings = { apply = 'ha', reset = 'hr' },
}
require('mini.surround').setup {
    mappings = {
        add = 'ys', delete = 'ds', find = '', find_left = '',
        highlight = '', replace = 'cs', update_n_lines = '',
        suffix_last = '', suffix_next = '',
    },
    search_method = 'cover_or_next',
}
vim.keymap.del('x', 'ys') -- visual mode uses `Sa`, see keymaps.lua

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

require 'plugins.oil'

-- code_runner
require 'code_runner'.setup({
    filetype = {
        python = "python3 -u",
        c = "cd $dir && gcc $fileName -o /tmp/$fileNameWithoutExt && /tmp/$fileNameWithoutExt",
    },
})

-- LSP: mason first, it adds the servers to $PATH
require('mason').setup()
-- blink.cmp does not support `applyKind`: without this, pyright items have no documentation
vim.lsp.config('*', {
    capabilities = { textDocument = { completion = { completionList = { applyKindSupport = false } } } },
})
vim.lsp.enable({ "lua_ls", "pyright", "ruff", "clangd", "tinymist" })

-- diagnostics: only a marker in the sign column, `<Leader>k` shows the message
vim.diagnostic.config {
    severity_sort = true,
    signs = {
        text = { '●', '●', '●', '●' }, -- error, warning, info, hint: told apart by color
        priority = 200, -- above mini.diff (199), they share one column
    },
}

-- blink.cmp (lazy on first insert mode)
vim.api.nvim_create_autocmd('InsertEnter', {
    once = true,
    callback = function()
        -- compile the rust matcher if missing, e.g. after an update (lua is used meanwhile)
        require("blink.cmp").build()
        require("blink.cmp").setup({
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
                documentation = { auto_show = false, window = { border = 'rounded' } },
                menu = { border = 'rounded' },
            },
            signature = { enabled = true, trigger = { enabled = false }, window = { border = 'rounded' } },
            cmdline = { enabled = false }, -- use the built-in one, see find.lua
            fuzzy = { implementation = "prefer_rust" },
        })
    end,
})
