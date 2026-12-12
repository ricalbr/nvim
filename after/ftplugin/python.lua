-- python

-- buffer-local settings
vim.opt_local.tabstop = 4
vim.opt_local.softtabstop = 4
vim.opt_local.shiftwidth = 4
vim.opt_local.expandtab = true
vim.opt_local.fileformat = "unix"
vim.opt_local.textwidth = 120
vim.opt_local.foldlevel = 99
vim.opt_local.foldlevelstart = 99

-- terminal buffer (buffer-local storage)
local function get_term_buf()
    return vim.b.python_term_buf
end

local function set_term_buf(buf)
    vim.b.python_term_buf = buf
end

local function run_python()
    vim.cmd("update")
    local file = vim.fn.expand("%:p")

    local term_buf = get_term_buf()
    local term_win = nil

    -- invalidate terminal if wiped
    if term_buf and not vim.api.nvim_buf_is_valid(term_buf) then
        term_buf = nil
        set_term_buf(nil)
    end

    -- find existing terminal window
    if term_buf then
        for _, win in ipairs(vim.api.nvim_list_wins()) do
            if vim.api.nvim_win_get_buf(win) == term_buf then
                term_win = win
                break
            end
        end
    end

    -- create terminal if not found
    if not term_win then
        vim.cmd("botright split")
        vim.cmd("terminal")
        term_buf = vim.api.nvim_get_current_buf()
        term_win = vim.api.nvim_get_current_win()
        vim.bo[term_buf].bufhidden = "wipe"
        set_term_buf(term_buf)
        -- store terminal job id for chansend
        vim.b.terminal_job_id = vim.bo[term_buf].channel
    else
        vim.api.nvim_set_current_win(term_win)
    end

    -- send command
    local job_id = vim.b.terminal_job_id
    if job_id then
        vim.fn.chansend(job_id, "python3 " .. vim.fn.shellescape(file) .. "\n")
    else
        vim.notify("Python terminal not ready", vim.log.levels.WARN)
    end

    -- scroll to bottom after output
    vim.defer_fn(function()
        if term_win and vim.api.nvim_win_is_valid(term_win) then
            vim.api.nvim_win_call(term_win, function()
                vim.cmd("normal! G")
            end)
        end
    end, 80)

    vim.cmd("wincmd p")
end

-- close terminal window
local function close_python_terminal()
    local term_buf = get_term_buf()
    if not term_buf then return end
    for _, win in ipairs(vim.api.nvim_list_wins()) do
        if vim.api.nvim_win_get_buf(win) == term_buf then
            vim.api.nvim_win_close(win, true)
            return
        end
    end
end

-- cleanup on buffer wipe
vim.api.nvim_create_autocmd('BufWipeout', {
    buffer = 0,
    once = true,
    callback = function()
        vim.b.python_term_buf = nil
    end,
})

-- keymaps
local opts = { buffer = true, silent = true }
vim.keymap.set("n", "<F7>", run_python, opts)
vim.keymap.set("i", "<F7>", function()
    vim.cmd("stopinsert")
    run_python()
end, opts)

-- close terminal in normal or terminal mode
vim.keymap.set({ "n", "t" }, "<Leader>tc", close_python_terminal, opts)