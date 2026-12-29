local map = require('util.ftmap')
vim.wo.spell = true
map('n', '<F5>', ':w<cr>:!typst compile %<cr>')
