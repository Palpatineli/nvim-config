local map = require('util.ftmap')
vim.wo.spell = true
map('n', '<F6>', function()
    local stem = vim.fn.expand('%:p:r')
    if stem == '' then
        return
    end
    for _, ext in ipairs({ 'aux', 'log', 'bbl', 'blg' }) do
        vim.fn.delete(stem .. '.' .. ext)
    end
end, { desc = 'Clean current TeX build files' })
map('v', '<c-i>', [[y:'<,'>s/\(<c-r>"\)/{\\it \1}/<CR>]])
map('v', '<c-b>', [[y:'<,'>s/\(<c-r>"\)/{\\bf \1}/<CR>]])
map('v', '<c-u>', [[y:'<,'>s/\(<c-r>"\)/\\underline{\1}/<CR>]])
