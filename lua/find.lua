-- native file finder and grep, mapped in keymaps.lua
local M = {}

vim.o.findfunc = "v:lua.require'find'.find"
vim.o.grepprg = 'rg --vimgrep --smart-case --hidden --glob=!.git'

function M.find(text)
    local files = vim.fn.systemlist { 'rg', '--files' }
    return text == '' and files or vim.fn.matchfuzzy(files, text)
end

-- show the matches while typing
vim.api.nvim_create_autocmd('CmdlineChanged', {
    pattern = ':',
    callback = function()
        if vim.startswith(vim.fn.getcmdline(), 'find ') then vim.fn.wildtrigger() end
    end,
})

local function grep(pattern)
    if not pattern or pattern == '' then return end
    vim.cmd.grep {
        args = { '--', vim.fn.shellescape(pattern) },
        bang = true,
        magic = { file = false, bar = false }, -- keep `%`, `#` and `|` literal
        mods = { silent = true },
    }
    vim.cmd.copen()
end

function M.grep() vim.ui.input({ prompt = 'Grep: ' }, grep) end

function M.grep_word() grep(vim.fn.expand('<cword>')) end

return M
