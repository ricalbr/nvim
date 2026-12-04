require('mini.ai').setup()
require('mini.align').setup()
require('mini.jump').setup()
require('mini.pairs').setup()
require('mini.trailspace').setup()
require('mini.icons').setup()

-- mini.indentscope
require('mini.indentscope').setup {
    symbol = '│',
    draw = {
        delay = 30,
        animation = function() return 0 end,
    },
}

-- mini.diff
require('mini.diff').setup {
    view = {
        style = 'sign',
        signs = { add = '▌', change = '▌', delete = '▸' },
    },
    mappings = { apply = 'ha', reset = 'hr' },
}
-- toggle git diff
vim.keymap.set('n', '<Leader>gf', [[:<C-u>lua MiniDiff.toggle_overlay()<CR>]],
    { silent = true, desc = 'Toggle Git diff' })

-- mini.surround
require('mini.surround').setup {
    mappings = {
        add            = 'ys', --  default  'sa'
        delete         = 'ds', --  default  'sd'
        find           = '',   --  default  'sf'
        find_left      = '',   --  default  'sF'
        highlight      = '',   --  default  'sh'
        replace        = 'cs', --  default  'sr'
        update_n_lines = '',   --  default  'sn'
        suffix_last    = '',
        suffix_next    = '',
    },
    search_method = 'cover_or_next',
}

-- remap adding surrounding to visual mode selection
vim.keymap.del('x', 'ys')
vim.keymap.set('x', 'S', [[:<C-u>lua MiniSurround.add('visual')<CR>]], { silent = true })

-- make special mapping for "add surrounding for line"
vim.keymap.set('n', 'yss', 'ys_', { remap = true })

-- mini.statusline - cache git branch to avoid spawning process on every render
vim.api.nvim_create_autocmd({ 'BufWritePost', 'DirChanged' }, {
    pattern = '*',
    callback = function() vim.b._cached_branch = nil end,
})

require('mini.statusline').setup {
    content = {
        active = function()
            local mode, mode_hl = MiniStatusline.section_mode { trunc_width = 120 }

            local function branch_name()
                if not vim.b._cached_branch then
                    local branch = vim.fn.system "git branch --show-current 2> /dev/null | tr -d '\n'"
                    vim.b._cached_branch = (branch ~= '' and '  ' .. branch) or ''
                end
                return vim.b._cached_branch
            end

            local function lsp()
                local count = {}
                local levels = {
                    errors = 'Error',
                    warnings = 'Warn',
                    info = 'Info',
                    hints = 'Hint',
                }

                for k, level in pairs(levels) do
                    count[k] = vim.tbl_count(vim.diagnostic.get(0, { severity = level }))
                end

                local parts = {}
                if count['errors'] > 0 then
                    table.insert(parts, ' ' .. count['errors'])
                end
                if count['warnings'] > 0 then
                    table.insert(parts, ' ' .. count['warnings'])
                end
                if count['hints'] > 0 then
                    table.insert(parts, ' ' .. count['hints'])
                end
                if count['info'] > 0 then
                    table.insert(parts, ' ' .. count['info'])
                end
                return table.concat(parts, ' ')
            end

            local function fileencoding()
                return string.format(' %s ', vim.bo.fileencoding):lower()
            end

            local function filename()
                local name = vim.fn.expand('%:t')
                if name == '' then
                    return '[No Name]'
                end
                return name
            end

            local filetype = MiniStatusline.section_fileinfo({ trunc_width = 120 })

            local function lineinfo()
                if vim.bo.filetype == 'alpha' then
                    return ''
                end
                return string.format(' %d:%d', vim.fn.line('.'), vim.fn.col('.'))
            end

            return MiniStatusline.combine_groups {
                { hl = mode_hl,  strings = { mode:upper() } },
                '%<', -- Mark general truncate point
                { hl = 'Normal', strings = { branch_name(), lsp() } },
                '%=', -- End left alignment
                { hl = 'Normal', strings = { filename(), "  ", filetype, fileencoding(), lineinfo() } },
            }
        end,
    },
}