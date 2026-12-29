return {
    {
        'folke/flash.nvim',
        event = 'VeryLazy',
        keys = {
            {
                's',
                mode = { 'n', 'x', 'o' },
                function()
                    require('flash').jump()
                end,
                desc = 'Flash',
            },
            {
                'S',
                mode = { 'n', 'x', 'o' },
                function()
                    require('flash').treesitter()
                end,
                desc = 'Flash Treesitter',
            },
        },
    },
    {
        'folke/snacks.nvim',
        priority = 1000,
        lazy = false,
        dependencies = { 'folke/trouble.nvim' },
        ---@return snacks.Config
        opts = function()
            return {
                bigfile = { enabled = true },
                explorer = { enabled = true },
                indent = { enabled = true },
                lazygit = { enabled = true },
                quickfile = { enabled = true },
                statuscolumn = { enabled = true },
                ---@class snacks.picker.Config
                picker = {
                    enabled = true,
                    actions = require('trouble.sources.snacks').actions,
                    win = { input = { keys = { ['<C-t>'] = { 'trouble_open', mode = { 'n', 'i' } } } } },
                },
                words = { enabled = true },
                zen = { enabled = true },
            }
        end,
        keys = {
            {
                '<F2>',
                function()
                    Snacks.explorer()
                end,
            },
            {
                '<F3>',
                function()
                    Snacks.zen()
                end,
            },
            {
                '<space>f',
                function()
                    Snacks.picker.git_files({ untracked = true })
                end,
                desc = 'Find Git Files',
            },
            {
                '<space>g',
                function()
                    Snacks.lazygit()
                end,
            },
            {
                '<space>a',
                function()
                    Snacks.picker.git_grep({ untracked = true })
                end,
                desc = 'Live Search',
            },
            {
                '<space>A',
                function()
                    Snacks.picker.grep_word({ live = true })
                end,
                desc = 'Visual selection or word',
                mode = { 'n', 'x' },
            },
            {
                '<space>D',
                function()
                    Snacks.picker.diagnostics()
                end,
                desc = 'Diagnostics',
            },
            {
                '<space>d',
                function()
                    Snacks.picker.diagnostics_buffer()
                end,
                desc = 'Buffer Diagnostics',
            },
            {
                'gd',
                function()
                    Snacks.picker.lsp_definitions()
                end,
                desc = 'Goto Definitions',
            },
            {
                'gi',
                function()
                    Snacks.picker.lsp_implementations()
                end,
                desc = 'Goto Implementations',
            },
            {
                'grr',
                function()
                    Snacks.picker.lsp_references()
                end,
                desc = 'Goto References',
            },
        },
    },
}
