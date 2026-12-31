-- mapping
vim.cmd([[ca w!! w !sudo tee "%"]])

for _, key in ipairs({ 'h', 'j', 'k', 'l' }) do
    vim.keymap.set('n', '<C-' .. key .. '>', '<C-w>' .. key, { silent = true })
    vim.keymap.set('t', '<C-' .. key .. '>', [[<C-\><C-n><C-w>]] .. key, { silent = true })
end
vim.keymap.set('n', '<space>r', vim.lsp.buf.rename, { desc = 'Rename symbol' })
vim.keymap.set('n', '<space>ca', vim.lsp.buf.code_action, { desc = 'Code action' })
require('util.codex').setup()
---- close buffer while keep split
vim.keymap.set('n', 'qq', function()
    vim.cmd([[bp|bd #]])
end, {})
---- replace word under cursor
vim.keymap.set('n', '<leader>e', [[:%s/\<<C-r><C-w>\>//<Left>]], { silent = true })
vim.keymap.set('n', '<leader>f', '<cmd>Format<cr>', { desc = 'Format buffer' })
vim.keymap.set('x', '<leader>f', ':Format<cr>', { desc = 'Format selected lines' })
---- Insert date time
vim.cmd([[iab <expr> dts strftime("%F %T")]])

-- Helix-style editing
for key, motion in pairs({ gh = '0', gl = '$', ge = 'G', x = 'V' }) do
    vim.keymap.set({ 'n', 'x' }, key, motion, { silent = true })
end
vim.keymap.set('n', 'd', 'x', { silent = true })
vim.keymap.set('n', 'U', '<c-r>', {})

if vim.treesitter.select then
    local function select_node(target)
        return function()
            vim.treesitter.select(target, vim.v.count1)
        end
    end
    vim.keymap.set('n', '<leader>tn', select_node('parent'), { desc = 'Select syntax node' })
    vim.keymap.set('x', '<leader>tk', select_node('parent'), { desc = 'Expand syntax selection' })
    vim.keymap.set('x', '<leader>tj', select_node('child'), { desc = 'Shrink syntax selection' })
    vim.keymap.set('x', '<leader>tl', select_node('extend_next'), { desc = 'Extend to next syntax node' })
end
