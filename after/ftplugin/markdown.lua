local map = require('util.ftmap')
map('n', '<leader>cl', require('util.codex').paste_section, { desc = 'Codex: paste Markdown section' })
vim.wo.spell = true
map('n', '<F5>', '<cmd>lua vim.ui.open(vim.api.nvim_buf_get_name(0))<cr>')
map('n', '<F6>', ':!cat % | pulldown-cmark -TSFLP > %<.html<cr>')

-- bold, italic and super/sub-script
map('v', '<c-b>', '<Esc>`>a**<Esc>`<i**<Esc>')
map('v', '<c-i>', '<Esc>`>a_<Esc>`<i_<Esc>')
map('v', '<c-a-u>', '<Esc>`>a^<Esc>`<i^<Esc>')
map('v', '<c-u>', '<Esc>`>a~<Esc>`<i~<Esc>')

map('n', '<CR>', 'gx', { remap = true, desc = 'Open link' })
map('n', '<leader>z', function()
    local root = vim.fs.root(0, '.git') or vim.fn.expand('%:p:h')
    Snacks.picker.grep({ dirs = { root }, search = vim.fn.expand('%:t:r'), regex = false })
end, { desc = 'Search for notes referencing this file' })
