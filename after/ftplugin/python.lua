local map = require('util.ftmap')
-- General
vim.wo.foldnestmax = 2
map('n', '<F5>', ':w<cr>:!python %<cr>')
map('i', '<F6>', 'import pdb; pdb.set_trace()')
map('n', '<F7>', 'A  # type: ignore<esc>')
