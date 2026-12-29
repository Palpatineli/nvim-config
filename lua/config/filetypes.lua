vim.filetype.add({
    extension = { txt = 'markdown', msc = 'mscgen', mmd = 'mermaid', pyx = 'pyrex', Rnw = 'rnoweb' },
})
vim.treesitter.language.register('json', 'jsonc')
