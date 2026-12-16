-- init.lua @ricalbr

-- set <space> as the leader key
vim.keymap.set({ 'n', 'v' }, '<Space>', '<Nop>', { silent = true })
vim.g.mapleader = ' '
vim.g.maplocalleader = ' '

-- general (fast settings first)
vim.o.undofile = true
vim.o.mouse = 'a'
vim.o.winborder = 'rounded'
vim.o.cursorline = true
vim.o.ignorecase = true
vim.o.shiftwidth = 4
vim.o.tabstop = 4
vim.o.smartindent = true
vim.o.number = true
vim.o.relativenumber = true
vim.o.termguicolors = true
vim.o.signcolumn = 'yes'
vim.o.pumheight = 10
vim.o.completeopt = 'menu,popup,fuzzy,noinsert'
vim.o.clipboard = 'unnamedplus,unnamed'
-- local function setup_clipboard()
--     local ok, osc52 = pcall(require, "vim.ui.clipboard.osc52")
--     if ok and type(osc52) == "table" and osc52.copy then
--         vim.g.clipboard = {
--             name = "OSC 52",
--             copy = {
--                 ["+"] = osc52.copy("+"),
--                 ["*"] = osc52.copy("*"),
--             },
--             -- Terminals rarely allow OSC 52 reads, so paste is left to the terminal
--             paste = {
--                 ["+"] = function() return { vim.fn.getreg('"'), "v" } end,
--                 ["*"] = function() return { vim.fn.getreg('"'), "v" } end,
--             },
--         }
--     else
--         vim.schedule(function() vim.o.clipboard = "unnamedplus" end)
--     end
-- end
-- setup_clipboard()


-- plugins (register only, don't load yet)
vim.pack.add({
    { src = 'https://github.com/stevearc/oil.nvim' },
    { src = 'https://github.com/echasnovski/mini.nvim' },
    { src = 'https://github.com/ibhagwan/fzf-lua' },
    { src = "https://github.com/nvim-treesitter/nvim-treesitter", version = "main" },
    { src = 'https://github.com/neovim/nvim-lspconfig' },
    { src = 'https://github.com/mason-org/mason.nvim' },
    { src = "https://github.com/Saghen/blink.cmp",                version = "v1.6.0" },
    { src = 'https://github.com/rafamadriz/friendly-snippets' },
    { src = 'https://github.com/junegunn/goyo.vim' },
    { src = 'https://github.com/catppuccin/nvim' },
    { src = "https://github.com/CRAG666/code_runner.nvim" },
})

-- UI: colorscheme early (fast)
require("catppuccin").setup({ transparent_background = true })
vim.cmd.colorscheme "catppuccin"

-- Essential keymaps/autocmds (lightweight)
require 'keymaps'
require 'autocmd'

-- Lazy-load heavy plugins after UI enters
vim.api.nvim_create_autocmd('UIEnter', {
    once = true,
    callback = function()
        -- Defer to next tick so UI renders first
        vim.schedule(function()
            -- mini.nvim (load only used modules)
            require('mini.ai').setup()
            require('mini.align').setup()
            require('mini.jump').setup()
            require('mini.pairs').setup()
            require('mini.trailspace').setup()
            require('mini.icons').setup()
            require('mini.indentscope').setup {
                symbol = '│',
                draw = { delay = 30, animation = function() return 0 end },
            }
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
            vim.keymap.del('x', 'ys')
            vim.keymap.set('x', 'Sa', [[:<C-u>lua MiniSurround.add('visual')<CR>]],
                { silent = true, desc = 'Add surrounding' })

            -- mini.snippets (comfortable Tab expand, Ctrl-j/k jump)
            require('mini.snippets').setup({
                snippets = {
                    require('mini.snippets').gen_loader.from_lang(),
                },
                mappings = {
                    expand = '<Tab>',
                    jump_next = '<C-j>',
                    jump_prev = '<C-k>',
                    stop = '<C-c>',
                },
            })

            -- mini.statusline (defer further)
            vim.defer_fn(function()
                require('mini.statusline').setup {
                    content = {
                        active = function()
                            local mode, mode_hl = MiniStatusline.section_mode { trunc_width = 120 }
                            local function branch_name()
                                if not vim.b._cached_branch then
                                    local branch = vim.fn.system("git branch --show-current 2> /dev/null | tr -d '\n'")
                                    vim.b._cached_branch = (branch ~= '' and '  ' .. branch) or ''
                                end
                                return vim.b._cached_branch
                            end
                            local function lsp()
                                local count = {}
                                local levels = {
                                    errors = vim.diagnostic.severity.ERROR,
                                    warnings = vim.diagnostic.severity.WARN,
                                    info = vim.diagnostic.severity.INFO,
                                    hints = vim.diagnostic.severity.HINT,
                                }
                                for k, level in pairs(levels) do
                                    count[k] = #vim.diagnostic.get(0, { severity = level })
                                end
                                local parts = {}
                                if count.errors > 0 then table.insert(parts, ' ' .. count.errors) end
                                if count.warnings > 0 then table.insert(parts, ' ' .. count.warnings) end
                                if count.hints > 0 then table.insert(parts, ' ' .. count.hints) end
                                if count.info > 0 then table.insert(parts, ' ' .. count.info) end
                                return table.concat(parts, ' ')
                            end
                            local function fileencoding()
                                return string.format(' %s ', vim.bo.fileencoding):lower()
                            end
                            local function filename()
                                local name = vim.fn.expand('%:t')
                                return name == '' and '[No Name]' or name
                            end
                            local filetype = MiniStatusline.section_fileinfo({ trunc_width = 120 })
                            local function lineinfo()
                                if vim.bo.filetype == 'alpha' then return '' end
                                return string.format(' %d:%d', vim.fn.line('.'), vim.fn.col('.'))
                            end
                            return MiniStatusline.combine_groups {
                                { hl = mode_hl,  strings = { mode:upper() } },
                                '%<', { hl = 'Normal', strings = { branch_name(), lsp() } },
                                '%=', { hl = 'Normal', strings = { filename(), "  ", filetype, fileencoding(), lineinfo() } },
                            }
                        end,
                    },
                }
            end, 50)
        end)

        -- oil.nvim (lazy-load on first use via keymap)
        vim.defer_fn(function()
            require 'plugins.oil'
        end, 100)

        -- fzf-lua (lazy)
        vim.defer_fn(function()
            require 'fzf-lua'.setup()
        end, 150)

        -- mason (not needed at startup)
        vim.defer_fn(function()
            require 'mason'.setup()
        end, 200)

        -- treesitter (lazy per filetype)
        vim.defer_fn(function()
            require('nvim-treesitter.configs').setup({
                ensure_installed = { 'lua', 'python', 'c', 'cpp', 'typst' },
                highlight = { enable = true },
                indent = { enable = true },
                incremental_selection = {
                    enable = true,
                    keymaps = {
                        init_selection = '<C-space>',
                        node_incremental = '<C-space>',
                        scope_incremental = false,
                        node_decremental = '<bs>',
                    },
                },
            })
        end, 250)

        -- LSP: enable on demand per filetype (not all at startup)
        vim.defer_fn(function()
            local function enable_lsp_for_ft(ft)
                if ft == 'lua' then
                    vim.lsp.enable('lua_ls')
                elseif ft == 'python' then
                    vim.lsp.enable('pyright')
                elseif ft == 'c' or ft == 'cpp' then
                    vim.lsp.enable('clangd')
                elseif ft == 'typst' then
                    vim.lsp.enable('tinymist')
                end
            end
            -- Enable for current buffer if applicable
            enable_lsp_for_ft(vim.bo.filetype)
            -- Enable for future buffers
            vim.api.nvim_create_autocmd('FileType', {
                pattern = { 'lua', 'python', 'c', 'cpp', 'typst' },
                callback = function(args)
                    enable_lsp_for_ft(args.match)
                end,
            })
        end, 300)

        -- blink.cmp (lazy on first insert mode)
        local blink_loaded = false
        vim.api.nvim_create_autocmd('InsertEnter', {
            once = true,
            callback = function()
                if blink_loaded then return end
                blink_loaded = true
                require("blink.cmp").setup({
                    keymap = {
                        preset = 'default',
                        ['<C-space>'] = { 'show', 'show_documentation', 'hide_documentation' },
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
                    completion = {
                        documentation = {
                            auto_show = true,
                            auto_show_delay_ms = 200,
                            window = { border = 'rounded', winblend = 0 },
                        },
                        menu = {
                            border = 'rounded',
                            winblend = 0,
                            draw = { columns = { { 'kind_icon' }, { 'label', 'label_description', gap = 1 }, { 'kind' } } },
                        },
                    },
                    signature = { enabled = true, window = { border = 'rounded' } },
                    sources = {
                        default = { 'lsp', 'path', 'snippets', 'buffer' },
                        -- Use native vim.snippet (populated by mini.snippets)
                        per_filetype = { markdown = { 'lsp', 'path', 'snippets', 'buffer' }, python = { 'lsp', 'path', 'snippets', 'buffer' } },
                    },
                    fuzzy = { implementation = "prefer_rust" },
                })
            end,
        })

        -- code_runner
        vim.defer_fn(function()
            require 'code_runner'.setup({
                filetype = {
                    python = "python3 -u",
                    c = "cd $dir && gcc $fileName -o /tmp/$fileNameWithoutExt && /tmp/$fileNameWithoutExt",
                },
            })
        end, 250)
    end,
})

-- treesitter folding (buffer-local via FileType autocmd)
vim.api.nvim_create_autocmd('FileType', {
    pattern = { 'lua', 'python', 'c', 'cpp', 'typst', 'rust', 'javascript', 'typescript' },
    callback = function()
        vim.wo.foldmethod = 'expr'
        vim.wo.foldexpr = 'v:lua.vim.treesitter.foldexpr()'
    end,
})
