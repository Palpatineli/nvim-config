local map = require('util.ftmap')
map('n', '<F5>', ':w<CR> :!R CMD BATCH %<CR> :!mv %.Rout rout/<CR>')
