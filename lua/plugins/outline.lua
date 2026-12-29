local function outline(action)
    return function()
        require('util.outline').run(action)
    end
end

return {
    {
        'folke/trouble.nvim',
        dependencies = 'nvim-tree/nvim-web-devicons',
        opts = {
            modes = {
                symbols = {
                    win = { position = 'right', size = 34 },
                    keys = {
                        h = 'fold_close',
                        l = 'fold_open',
                        H = 'fold_close_recursive',
                        L = 'fold_open_recursive',
                    },
                },
            },
        },
        keys = {
            { '<space>x', '<cmd>Trouble diagnostics toggle<cr>', desc = 'Diagnostics' },
            { '<space>w', '<cmd>Trouble diagnostics toggle filter.buf=0<cr>', desc = 'Buffer diagnostics' },
            { '<space>l', '<cmd>Trouble lsp toggle<cr>', desc = 'LSP results' },
            { '<space>o', outline('toggle'), desc = 'Toggle outline' },
            { '<space>O', outline('picker'), desc = 'Find symbol' },
            { '[o', outline('prev'), desc = 'Previous symbol' },
            { ']o', outline('next'), desc = 'Next symbol' },
        },
    },
    {
        'stevearc/aerial.nvim',
        lazy = true,
        opts = {
            backends = { 'treesitter', 'markdown', 'local_symbols' },
            filter_kind = false,
            show_guides = true,
            close_automatic_events = { 'switch_buffer' },
            guides = { mid_item = '├╴', last_item = '└╴' },
            layout = { default_direction = 'right', min_width = 34, max_width = 34 },
            keymaps = {
                o = function()
                    local aerial = require('aerial')
                    aerial.select()
                    aerial.close()
                end,
                ['<Esc>'] = 'actions.close',
                ['<C-j>'] = false,
                ['<C-k>'] = false,
            },
        },
    },
}
