local autocmd = vim.api.nvim_create_autocmd
local function augroup(name)
    return vim.api.nvim_create_augroup('nvim' .. name, { clear = true })
end

-- close utility buffers with q, and leave them out of the buffer list
autocmd('FileType', {
    group = augroup 'close_with_q',
    pattern = { 'git', 'help', 'man', 'lspinfo', 'oil', 'qf' },
    callback = function(event)
        vim.bo[event.buf].buflisted = false
        vim.schedule(function()
            vim.keymap.set('n', 'q', function()
                vim.cmd.close()
                pcall(vim.api.nvim_buf_delete, event.buf, { force = true })
            end, { buffer = event.buf, silent = true, desc = 'Quit buffer' })
        end)
    end,
})

-- warn if buffer has been modified outside of vim
autocmd({ 'FocusGained', 'TermClose', 'TermLeave' }, {
    group = augroup 'checktime',
    callback = function()
        if vim.bo.buftype ~= 'nofile' then vim.cmd.checktime() end
    end,
})

-- highlight on yank
autocmd('TextYankPost', {
    group = augroup 'highlight_yank',
    callback = function() vim.hl.hl_op() end,
})

-- go to last loc when opening a buffer
autocmd('BufReadPost', {
    group = augroup 'last_loc',
    callback = function(event)
        if vim.bo[event.buf].filetype == 'gitcommit' then return end
        -- `pcall`: the mark may be missing, or after the end of the file
        pcall(vim.api.nvim_win_set_cursor, 0, vim.api.nvim_buf_get_mark(event.buf, '"'))
    end,
})

-- don't auto comment new line
autocmd('BufWinEnter', {
    group = augroup 'no_comment_newline',
    command = 'set formatoptions-=cro',
})

-- set 'spelllang' from the most common words at the beginning of the file, both languages if unsure
local function detect_language(buf)
    local text = table.concat(vim.api.nvim_buf_get_lines(buf, 0, 200, false), ' '):lower()
    local function count(words)
        local n = 0
        for _, word in ipairs(words) do
            n = n + select(2, text:gsub('%f[%w]' .. word .. '%f[%W]', ''))
        end
        return n
    end
    local en, it = count { 'the', 'and', 'of', 'to', 'is', 'are', 'that' }, count { 'il', 'di', 'che', 'e', 'la', 'per', 'una' }
    vim.bo[buf].spelllang = en == it and 'en,it' or en > it and 'en' or 'it'
end

-- enable spell checking for prose
autocmd('FileType', {
    group = augroup 'wrap_spell',
    pattern = vim.g.prose,
    callback = function(event)
        vim.opt_local.wrap = true
        if event.match ~= 'gitcommit' then
            detect_language(event.buf)
            autocmd('BufWritePost', {
                group = augroup('spelllang' .. event.buf),
                buffer = event.buf,
                callback = function() detect_language(event.buf) end,
            })
        end
        -- loading the dictionaries is slow: do it after the text is drawn
        local win = vim.api.nvim_get_current_win()
        vim.schedule(function()
            if vim.api.nvim_win_is_valid(win) and vim.api.nvim_win_get_buf(win) == event.buf then
                -- the compiled words are not in git: rebuild them after a clone or a pull
                local words = vim.o.spellfile
                if vim.fn.getftime(words) > vim.fn.getftime(words .. '.spl') then
                    vim.cmd.mkspell { words, bang = true, mods = { silent = true } }
                end
                vim.wo[win][0].spell = true
            end
        end)
    end,
})

-- narrow indentation
autocmd('FileType', {
    group = augroup 'marker_folds',
    pattern = { 'conf', 'vim', 'zsh' },
    callback = function()
        vim.opt_local.shiftwidth = 2
        vim.opt_local.tabstop = 2
        vim.opt_local.softtabstop = 2
    end,
})

-- remove trailing white space, without moving the cursor
autocmd('BufWritePre', {
    group = augroup 'trailspace',
    callback = function()
        local view = vim.fn.winsaveview()
        vim.cmd [[keepjumps %s/\s\+$//e]]
        vim.fn.winrestview(view)
    end,
})

-- nohighlight when search count is zero (vim-cool substitute)
autocmd('CursorMoved', {
    group = augroup 'auto_hlsearch',
    callback = function()
        if vim.v.hlsearch == 1 and vim.fn.searchcount().exact_match == 0 then
            vim.schedule(function() vim.cmd.nohlsearch() end)
        end
    end,
})

-- LSP auto-format on save
autocmd('LspAttach', {
    group = augroup 'lsp_format',
    callback = function(args)
        local client = assert(vim.lsp.get_client_by_id(args.data.client_id))

        if client:supports_method('textDocument/willSaveWaitUntil')
            or not client:supports_method('textDocument/formatting') then
            return
        end

        autocmd('BufWritePre', {
            group = augroup('lsp_format' .. args.buf), -- one per buffer: `augroup` clears the group
            buffer = args.buf,
            callback = function()
                vim.lsp.buf.format({ bufnr = args.buf, client_id = client.id, timeout_ms = 1000 })
            end,
        })
    end,
})

-- overload q and w command
vim.cmd 'command! Q q'
vim.cmd 'command! W w'
vim.cmd 'command! Wq wq'

-- write file with sudo
vim.cmd.cnoreabbrev { 'w!!', 'w !sudo tee > /dev/null %<CR>' }
