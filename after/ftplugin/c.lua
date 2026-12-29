local map = require('util.ftmap')
map('n', '<F5>', ':w<CR>:!gcc -std=c99 -O3 % -o %<<CR>')
