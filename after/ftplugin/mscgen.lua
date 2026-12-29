local map = require('util.ftmap')
map('n', '<F5>', ':w<CR> :!mscgen -T svg -i % -o %<.svg<CR>')
