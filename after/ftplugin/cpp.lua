local map = require('util.ftmap')
vim.bo.cino = 'j1,(0,ws,Ws'
map('n', '<F5>', ':wa<CR>:!clang++ % -o %< -Ofast -lstdc++ -std=c++17 -pthread<CR>')
