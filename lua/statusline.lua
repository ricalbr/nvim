-- native statusline in the style of vscode, a single one for all the windows
local M = {}

vim.o.laststatus = 3
vim.o.showmode = false
vim.o.statusline = "%{%v:lua.require'statusline'.render()%}"

local modes = { -- label, MiniStatuslineMode* highlight
    n = { 'NORMAL', 'Normal' },
    i = { 'INSERT', 'Insert' },
    v = { 'VISUAL', 'Visual' },
    V = { 'V-LINE', 'Visual' },
    ['\22'] = { 'V-BLOCK', 'Visual' },
    s = { 'SELECT', 'Visual' },
    R = { 'REPLACE', 'Replace' },
    c = { 'COMMAND', 'Command' },
    t = { 'TERMINAL', 'Other' },
}
local eol = { unix = 'LF', dos = 'CRLF', mac = 'CR' }
local branch = ''

-- read the branch in the background, only when it may have changed
vim.api.nvim_create_autocmd({ 'UIEnter', 'DirChanged', 'FocusGained', 'ShellCmdPost', 'TermLeave' }, {
    group = vim.api.nvim_create_augroup('nvimstatusline', { clear = true }),
    callback = function()
        vim.system({ 'git', 'branch', '--show-current' }, { text = true }, vim.schedule_wrap(function(out)
            local name = vim.fn.strcharpart(vim.trim(out.stdout), 0, 18):gsub('%%', '%%%%')
            branch = name ~= '' and '\u{ea68} ' .. name or ''
            vim.cmd.redrawstatus()
        end))
    end,
})

-- mode and branch have a fixed width, so that nothing moves when they change
function M.render()
    local label, highlight = unpack(modes[vim.fn.mode()] or { 'OTHER', 'Other' })
    local count = vim.diagnostic.count(0) -- indexed by severity: 1 error, 2 warning
    local ft = vim.bo.filetype
    local icon = MiniIcons and ft ~= '' and MiniIcons.get('filetype', ft) .. ' ' or '' -- loaded after the first screen
    local encoding = vim.bo.fileencoding ~= '' and vim.bo.fileencoding or vim.o.encoding
    return table.concat {
        ('%%#MiniStatuslineMode%s# %-8s '):format(highlight, label),
        '%#Normal#%< %-8(' .. branch .. '%)',
        ('  \u{ea87} %d \u{ea6c} %d'):format(count[1] or 0, count[2] or 0),
        '%=%t  Ln %{line(".")}, Col %v',
        '  ' .. encoding:upper() .. '  ' .. eol[vim.bo.fileformat] .. '  ' .. icon .. ft .. ' ',
    }
end

return M
