-- native file finder and grep, mapped in keymaps.lua
local M = {}

vim.o.findfunc = "v:lua.require'find'.find"
vim.o.grepprg = 'rg --vimgrep --smart-case --hidden --glob=!.git'

-- files and directories left out when finding all the files
local blacklist = { '.git', '.venv', 'venv', 'node_modules', '__pycache__', '.*_cache', '*.pyc', '*.o' }

M.all = false -- also find hidden and git-ignored files, until the command line is left

function M.find(text, completing)
    -- `:find` runs after `all` is reset: take an existing path as it is
    if not completing and vim.fn.filereadable(text) == 1 then return { text } end
    local cmd = { 'rg', '--files' }
    if M.all then
        vim.list_extend(cmd, { '--hidden', '--no-ignore' })
        for _, name in ipairs(blacklist) do table.insert(cmd, '--glob=!' .. name) end
    end
    local files = vim.fn.systemlist(cmd)
    return text == '' and files or vim.fn.matchfuzzy(files, text)
end

-- show the matches while typing
vim.api.nvim_create_autocmd('CmdlineChanged', {
    pattern = ':',
    callback = function()
        if vim.startswith(vim.fn.getcmdline(), 'find ') then vim.fn.wildtrigger() end
    end,
})

-- <CR> opens the selected match, the first one by default
vim.api.nvim_create_autocmd('CmdlineLeavePre', {
    pattern = ':',
    callback = function()
        local info = vim.fn.cmdcomplete_info()
        local match = info.pum_visible == 1 and info.matches[info.selected + 1]
        if vim.v.char == '\r' and match and vim.startswith(vim.fn.getcmdline(), 'find ') then
            vim.fn.setcmdline('find ' .. vim.fn.fnameescape(match))
        end
    end,
})

vim.api.nvim_create_autocmd('CmdlineLeave', { pattern = ':', callback = function() M.all = false end })

-- grep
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
