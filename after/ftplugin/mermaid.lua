local map = require('util.ftmap')
map('n', '<F5>', ':w<CR>:!mmdc -i % -o %<.svg --iconPacks=@iconify-json/carbon<CR>')
