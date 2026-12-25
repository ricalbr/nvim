local autocmd = vim.api.nvim_create_autocmd
local function augroup(name)
    return vim.api.nvim_create_augroup('nvim' .. name, { clear = true })
end

-- dont list quickfix buffers
autocmd('FileType', {
    group = augroup 'quickfix',
    pattern = 'qf',
    callback = function()
        vim.opt_local.buflisted = false
    end,
})

-- map q to :close for utility buffers
autocmd({ 'FileType' }, {
    group = augroup 'close_with_q',
    pattern = { 'git', 'help', 'man', 'lspinfo', 'oil', 'qf' },
    callback = function(event)
        vim.bo[event.buf].buflisted = false
        vim.schedule(function()
            vim.keymap.set('n', 'q', function()
                vim.cmd 'close'
                pcall(vim.api.nvim_buf_delete, event.buf, { force = true })
            end, {
                buffer = event.buf,
                silent = true,
                desc = 'Quit buffer',
            })
        end)
    end,
})

-- warn if buffer has been modified outside of vim
autocmd({ 'FocusGained', 'TermClose', 'TermLeave' }, {
    group = augroup 'checktime',
    callback = function()
        if vim.bo.buftype ~= 'nofile' then
            vim.cmd 'checktime'
        end
    end,
})

-- highlight on yank
autocmd('TextYankPost', {
    group = augroup 'highlight_yank',
    callback = function()
        vim.hl.hl_op()
    end,
})

-- go to last loc when opening a buffer
autocmd('BufReadPost', {
    group = augroup 'last_loc',
    callback = function(event)
        local exclude = { 'gitcommit' }
        local buf = event.buf
        if vim.tbl_contains(exclude, vim.bo[buf].filetype) then
            return
        end
        local mark = vim.api.nvim_buf_get_mark(buf, '"')
        local lcount = vim.api.nvim_buf_line_count(buf)
        if mark[1] > 0 and mark[1] <= lcount then
            pcall(vim.api.nvim_win_set_cursor, 0, mark)
        end
    end,
})

-- don't auto comment new line
autocmd({ 'BufWinEnter' }, {
    group = augroup 'no_comment_newline',
    callback = function()
        vim.cmd 'set formatoptions-=cro'
    end,
})

-- set 'spelllang' from the most common words at the beginning of the file, both languages if unsure
local common_words = {
    en = ' the and of to is are that for with this ',
    it = ' il di che e la per non una sono con del è ',
}
local function detect_language(buf)
    local count = { en = 0, it = 0 }
    local text = table.concat(vim.api.nvim_buf_get_lines(buf, 0, 200, false), ' '):lower()
    for word in text:gmatch '[^%s%p]+' do
        for lang, words in pairs(common_words) do
            if words:find(' ' .. word .. ' ', 1, true) then count[lang] = count[lang] + 1 end
        end
    end
    local lang = count.en == count.it and 'en,it' or count.en > count.it and 'en' or 'it'
    if vim.bo[buf].spelllang == lang then return end
    vim.bo[buf].spelllang = lang
    if lang == 'it' then -- the grammar is checked only in English
        for _, client in ipairs(vim.lsp.get_clients { bufnr = buf, name = 'ltex_plus' }) do
            vim.lsp.buf_detach_client(buf, client.id)
        end
    end
end

-- enable spell checking for certain file types
autocmd('FileType', {
    group = augroup 'wrap_spell',
    pattern = { 'text', 'tex', 'plaintex', 'typst', 'gitcommit', 'markdown' },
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

-- remove trailing white space
autocmd("BufWritePre", {
    group = augroup 'trailspace',
    pattern = "*",
    callback = function()
        vim.cmd([[%s/\s\+$//e]])
    end,
})

-- nohighlight when search count is zero (vim-cool substitute)
autocmd('CursorMoved', {
    group = augroup 'auto_hlsearch',
    callback = function()
        if vim.v.hlsearch == 1 and vim.fn.searchcount().exact_match == 0 then
            vim.schedule(function() vim.cmd.nohlsearch() end)
        end
    end
})

-- LSP auto-format on save
autocmd('LspAttach', {
    group = augroup 'lsp_format',
    callback = function(args)
        local client = assert(vim.lsp.get_client_by_id(args.data.client_id))

        if not client:supports_method('textDocument/willSaveWaitUntil')
            and client:supports_method('textDocument/formatting') then
            autocmd('BufWritePre', {
                group = augroup('lsp_format' .. args.buf), -- one per buffer: `augroup` clears the group
                buffer = args.buf,
                callback = function()
                    vim.lsp.buf.format({ bufnr = args.buf, client_id = client.id, timeout_ms = 1000 })
                end,
            })
        end
    end,
})

-- overload q and w command
vim.api.nvim_command 'command! Q q'
vim.api.nvim_command 'command! W w'
vim.api.nvim_command 'command! Wq wq'

-- write file with sudo
vim.cmd.cnoreabbrev { 'w!!', 'w !sudo tee > /dev/null %<CR>' }
