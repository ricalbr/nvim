-- grammar of the English prose files: spelling is checked by neovim
return {
    filetypes = { 'text', 'markdown', 'tex', 'plaintex', 'typst', 'gitcommit' },
    root_dir = function(buf, on_dir)
        if vim.bo[buf].spelllang ~= 'it' then on_dir(vim.fn.getcwd()) end
    end,
    settings = { ['harper-ls'] = { diagnosticSeverity = 'error', linters = { SpellCheck = false } } },
    -- message below the current line
    on_attach = function(client)
        vim.diagnostic.config({ virtual_lines = { current_line = true } }, vim.lsp.diagnostic.get_namespace(client.id))
    end,
}
