-- grammar of the prose files, only English: spelling is checked by neovim
return {
    cmd_env = { JAVA_HOME = '' }, -- use the java included in the package, the system one is too old
    filetypes = { 'text', 'markdown', 'tex', 'plaintex', 'typst', 'gitcommit' },
    root_dir = function(buf, on_dir)
        if vim.bo[buf].spelllang ~= 'it' then on_dir(vim.fs.root(buf, '.git') or vim.fn.getcwd()) end
    end,
    settings = {
        ltex = {
            enabled = { 'plaintext', 'markdown', 'latex', 'tex', 'typst', 'gitcommit' },
            language = 'en-US',
            diagnosticSeverity = 'error', -- underlined, as the spelling mistakes
            disabledRules = { ['en-US'] = { 'MORFOLOGIK_RULE_EN_US' } }, -- spelling
        },
    },
    -- message below the current line, only for this server
    on_attach = function(client)
        vim.diagnostic.config({ virtual_lines = { current_line = true } }, vim.lsp.diagnostic.get_namespace(client.id))
    end,
}
