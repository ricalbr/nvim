return {
    root_markers = { '.git' },
    settings = { formatterMode = 'typstyle' },
    -- :ExportPdf, :ExportSvg... for the keymaps in after/ftplugin/typst.lua
    on_attach = function(client, buf)
        for _, format in ipairs { 'Svg', 'Png', 'Pdf', 'Html', 'Markdown' } do
            vim.api.nvim_buf_create_user_command(buf, 'Export' .. format, function()
                client:exec_cmd({
                    title = 'Export ' .. format,
                    command = 'tinymist.export' .. format,
                    arguments = { vim.api.nvim_buf_get_name(buf) },
                }, { bufnr = buf })
            end, { desc = 'Export to ' .. format })
        end
    end,
}
