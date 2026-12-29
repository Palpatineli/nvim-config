return {
    {
        'stevearc/conform.nvim',
        cmd = 'Format',
        config = function()
            require('conform').setup({
                formatters_by_ft = {
                    lua = { 'stylua' },
                    python = { 'ruff_organize_imports', 'ruff_format' },
                    json = { 'prettier' },
                    typescript = { 'prettierd', 'prettier', stop_after_first = true },
                    javascript = { 'prettierd', 'prettier', stop_after_first = true },
                },
            })
            vim.api.nvim_create_user_command('Format', function(args)
                local range = nil
                if args.range > 0 then
                    local end_line = vim.api.nvim_buf_get_lines(0, args.line2 - 1, args.line2, true)[1]
                    range = {
                        start = { args.line1, 0 },
                        ['end'] = { args.line2, end_line:len() },
                    }
                end
                require('conform').format({ async = true, lsp_format = 'fallback', range = range })
            end, { range = true })
        end,
    },
}
