-- Filetypes without an upstream Aerial query. Index declarations, not every line.
local patterns = {
    dockerfile = { '^%s*([Ff][Rr][Oo][Mm]%s+.+)' },
    haskell = { "^([%w_']+)%s*::", '^(data%s+[%w_]+)', '^(class%s+[%w_]+)', '^(module%s+[%w_.]+)' },
    pyrex = { '^%s*(c?def%s+[^:(]+)', '^%s*(cpdef%s+[^:(]+)', '^%s*(class%s+[%w_]+)' },
    mermaid = {
        '^%s*(subgraph%s+.+)',
        '^%s*(section%s+.+)',
        '^%s*(participant%s+.+)',
        '^%s*(class%s+[%w_]+)',
        '^%s*([%w_]+)%s*[%[({%-]',
    },
    dot = { '^%s*(%a*graph%s+[%w_]+)', '^%s*([%w_]+)%s*[%[%-]' },
    mscgen = { '^%s*([%w_]+%s*[%-<=>]+%s*[%w_]+)', 'label%s*=%s*"([^"]+)"' },
    rnoweb = { '^%s*\\%a*section%*?{([^}]+)}', '^%s*<<(.-)>>=' },
}
local M = {}
function M.is_supported(buf)
    return patterns[vim.bo[buf].filetype] ~= nil, 'No declaration patterns'
end
function M.fetch_symbols_sync(buf)
    local ft = vim.bo[buf].filetype
    local items = {}
    for i, line in ipairs(vim.api.nvim_buf_get_lines(buf, 0, -1, false)) do
        for _, pattern in ipairs(patterns[ft]) do
            local name = line:match(pattern)
            if name then
                if #items > 0 then
                    items[#items].end_lnum = i - 1
                end
                table.insert(items, {
                    name = name ~= '' and name or 'Chunk',
                    kind = 'Object',
                    level = 0,
                    lnum = i,
                    col = 0,
                    end_lnum = vim.api.nvim_buf_line_count(buf),
                    end_col = 0,
                })
                break
            end
        end
    end
    require('aerial.backends').set_symbols(buf, items, { backend_name = 'local_symbols', lang = ft })
end
M.fetch_symbols = M.fetch_symbols_sync
local group = vim.api.nvim_create_augroup('LocalOutline', {})
function M.attach(buf)
    vim.api.nvim_create_autocmd({ 'TextChanged', 'InsertLeave' }, {
        group = group,
        buffer = buf,
        callback = function()
            M.fetch_symbols(buf)
        end,
    })
end
function M.detach(buf)
    vim.api.nvim_clear_autocmds({ group = group, buffer = buf })
end
return M
