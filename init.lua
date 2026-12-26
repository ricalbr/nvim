-- init.lua

-- cache compiled lua modules
vim.loader.enable()

-- set <space> as the leader key (before any mapping is defined)
vim.g.mapleader = ' '
vim.g.maplocalleader = ' '

-- filetypes of prose: spell checking, grammar and completion depend on it
vim.g.prose = { 'text', 'markdown', 'tex', 'plaintex', 'typst', 'gitcommit' }

-- general options
vim.o.undofile = true
vim.o.mouse = 'a'
vim.o.cursorline = true
vim.o.ignorecase = true
vim.o.shiftwidth = 4
vim.o.tabstop = 4
vim.o.smartindent = true
vim.o.number = true
vim.o.relativenumber = true
vim.o.termguicolors = true
vim.o.winborder = 'rounded'
vim.o.signcolumn = 'yes'
vim.o.inccommand = 'split'
vim.o.pumheight = 10
vim.o.scrolloff = 10
vim.o.foldnestmax = 1
vim.o.foldminlines = 5
vim.o.confirm = true
vim.o.wildmode = 'noinsert:full'
vim.o.wildoptions = 'pum,fuzzy'
vim.o.completeopt = 'menu,popup,fuzzy,noinsert'
vim.o.updatetime = 500 -- delay of the grammar message below the current line
vim.o.spellsuggest = 'fast,10' -- the default also ranks by sound, bad when the first letter is wrong
vim.o.spellfile = vim.fn.stdpath 'config' .. '/spell/words.utf-8.add' -- shared by all the languages
vim.opt.guicursor:append('n-v-c-sm-i-ci-ve-r-cr-o:Cursor') -- color from the colorscheme

-- the clipboard provider is slow to load, set it up after startup
vim.schedule(function()
    -- Ensure Wayland clipboard provider (wl-copy/wl-paste) is used
    if vim.fn.executable('wl-copy') == 1 and vim.fn.executable('wl-paste') == 1 then
        vim.g.clipboard = {
            name = 'wl-clipboard',
            copy = { ['+'] = 'wl-copy', ['*'] = 'wl-copy' },
            paste = { ['+'] = 'wl-paste --no-newline', ['*'] = 'wl-paste --no-newline' },
            cache_enabled = 1,
        }
    end
    vim.o.clipboard = 'unnamedplus'
end)

-- colorscheme
vim.cmd.colorscheme('minus')

-- no plugin uses the python provider
vim.g.loaded_python3_provider = 0

require 'keymaps'
require 'autocmd'
require 'find'
require 'statusline'

-- plugins are loaded right after the first screen is drawn
vim.api.nvim_create_autocmd('UIEnter', {
    once = true,
    callback = function()
        vim.schedule(function()
            require 'plugins'
            require 'treesitter'
        end)
    end,
})
