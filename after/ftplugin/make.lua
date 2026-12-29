local map = require('util.ftmap')
vim.bo.expandtab = false
map('n', '<F5>', ':w<CR>:!make -f %<CR>')
