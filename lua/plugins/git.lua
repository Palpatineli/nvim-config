return {
    { 'akinsho/git-conflict.nvim', opts = {} },
    {
        'lewis6991/gitsigns.nvim',
        event = { 'BufReadPre', 'BufNewFile' },
        opts = {
            current_line_blame = false,
            preview_config = { border = 'rounded' },
            on_attach = function(buf)
                local gs = require('gitsigns')
                local function map(key, action, desc, mode)
                    vim.keymap.set(mode or 'n', key, action, { buffer = buf, desc = 'Git: ' .. desc })
                end
                local function move(dir, key)
                    return function()
                        if vim.wo.diff then
                            vim.cmd.normal({ args = { key }, bang = true })
                        else
                            gs.nav_hunk(dir)
                        end
                    end
                end
                map(']c', move('next', ']c'), 'Next change')
                map('[c', move('prev', '[c'), 'Previous change')
                map('<leader>hs', gs.stage_hunk, 'Toggle stage hunk')
                map('<leader>hs', function()
                    gs.stage_hunk({ vim.fn.line('v'), vim.fn.line('.') })
                end, 'Toggle stage lines', 'x')
                map('<leader>hr', gs.reset_hunk, 'Reset hunk')
                map('<leader>hp', gs.preview_hunk, 'Preview hunk')
                map('<leader>hb', function()
                    gs.blame_line({ full = true })
                end, 'Blame line')
                map('<leader>hB', gs.toggle_current_line_blame, 'Toggle inline blame')
                map('<leader>hd', gs.diffthis, 'Diff against index')
                map('ih', gs.select_hunk, 'Select hunk', { 'o', 'x' })
            end,
        },
    },
}
