local map = require('util.ftmap')
-- output as SVG files
map('n', '<F5>', ':w<CR> :!dot -Tsvg % -o %<.svg <CR>')
map('n', '<F6>', ':w<CR> :!neato -Tsvg % -o %<.svg <CR>')
map('n', '<F7>', ':w<CR> :!sfdp -Tsvg % -o %<.svg <CR>')
