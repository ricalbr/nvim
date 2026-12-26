-- treesitter: highlight, folds and indentation
-- Compiling the queries of a language takes up to 400 ms (cpp), once per session:
-- this is loaded after the first screen is drawn, and queries are only looked up here

local function has_query(lang, name)
    return #vim.treesitter.query.get_files(lang, name) > 0
end

---@param buf integer the buffer in the current window
---@return boolean attached false if there is no parser for the buffer
local function attach(buf)
    local lang = vim.treesitter.language.get_lang(vim.bo[buf].filetype)
    if not lang or not vim.treesitter.language.add(lang) then return false end

    -- some built-in ftplugins (lua, markdown, help) have already started it
    if not vim.treesitter.highlighter.active[buf] then
        -- parse first, or the text is drawn without colors for a moment (15 ms for 1500 lines);
        -- big files are parsed in the background
        local size = vim.api.nvim_buf_get_offset(buf, vim.api.nvim_buf_line_count(buf))
        if size < 500000 then vim.treesitter.get_parser(buf, lang):parse() end
        vim.treesitter.start(buf, lang)
    end

    -- [0][0] keeps the options local to this buffer; a foldmethod set by a ftplugin wins
    if vim.wo.foldmethod == 'manual' and has_query(lang, 'folds') then
        vim.wo[0][0].foldmethod = 'expr'
        vim.wo[0][0].foldexpr = 'v:lua.vim.treesitter.foldexpr()'
        -- vim.wo[0][0].foldcolumn = '1'
    end

    if has_query(lang, 'indents') then
        vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
    end
    return true
end

-- attach, installing the parser first if it is missing and there is one
local function setup(buf)
    if attach(buf) or vim.bo[buf].buftype ~= '' then return end
    local lang = vim.treesitter.language.get_lang(vim.bo[buf].filetype)
    if not require('nvim-treesitter.parsers')[lang] then return end

    require('nvim-treesitter').install(lang):await(vim.schedule_wrap(function()
        if vim.api.nvim_buf_is_valid(buf) then
            vim.api.nvim_buf_call(buf, function() attach(buf) end)
        end
    end))
end

vim.api.nvim_create_autocmd('FileType', {
    group = vim.api.nvim_create_augroup('nvimtreesitter', { clear = true }),
    callback = function(ev) setup(ev.buf) end,
})

-- files opened before this module was loaded
for _, win in ipairs(vim.api.nvim_list_wins()) do
    vim.api.nvim_win_call(win, function() setup(vim.api.nvim_get_current_buf()) end)
end
