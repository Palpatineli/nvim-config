local map = require('util.ftmap')
map('n', '<F5>', '<cmd>Format<cr>', { desc = 'Format JSON' })

local add_comma = function()
    local line = vim.api.nvim_get_current_line()
    local should_add_comma = string.find(line, '[^,{[]$')
    if should_add_comma then
        return 'A,<cr>'
    else
        return 'o'
    end
end

map('n', 'o', add_comma, { expr = true })
