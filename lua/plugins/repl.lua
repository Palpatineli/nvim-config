return {
    {
        'Vigemus/iron.nvim',
        ft = { 'python', 'lua', 'scala' },
        init = function()
            vim.api.nvim_create_autocmd('FileType', {
                pattern = { 'python', 'lua', 'scala' },
                callback = function()
                    local map = require('util.ftmap')
                    map('n', ';<Space>', function()
                        require('iron.core').send_code_block(true)
                    end, { desc = 'Send block and advance' })
                    map('x', ';<Space>', function()
                        require('iron.core').visual_send()
                    end, { desc = 'Send selection to REPL' })
                end,
            })
        end,
        config = function()
            local iron = require('iron.core')
            local view = require('iron.view')
            local common = require('iron.fts.common')
            iron.setup({
                config = {
                    scratch_repl = true,
                    repl_definition = {
                        python = {
                            command = { 'ipython', '--no-autoindent' },
                            format = common.bracketed_paste_python,
                            block_dividers = { '# %%', '#%%' },
                            env = { PYTHON_BASIC_REPL = '1' }, --this is needed for python3.13 and up.
                        },
                    },
                    repl_filetype = function(bufnr, ft)
                        return ft
                    end,
                    repl_open_cmd = view.split.botright(40),
                },
                highlight = { italic = true },
                ignore_blank_lines = true,
            })
        end,
    },
}
