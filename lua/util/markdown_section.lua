-- Walk only document sections, ignoring headings inside quotes, lists and code.
-- Setext headings can share a section node, so track the actual heading levels.
local function headings(node)
    for child in node:iter_children() do
        local kind = child:type()
        if kind == 'section' then
            headings(child)
        elseif kind == 'atx_heading' or kind == 'setext_heading' then
            local marker = kind == 'atx_heading' and child:named_child(0)
                or child:named_child(child:named_child_count() - 1)
            local first, _, last, col = child:range()
            coroutine.yield({
                level = tonumber(marker:type():match('_h(%d)_')),
                first = first,
                body = last + (col > 0 and 1 or 0),
            })
        end
    end
end

return function(buf, row, count)
    local parser = vim.treesitter.get_parser(buf, 'markdown')
    if not parser then
        return nil, 'Markdown parser unavailable'
    end
    local root = parser:parse()[1]:root()
    local stack = {}
    local stop = vim.api.nvim_buf_line_count(buf)
    local include_heading = false
    for h in coroutine.wrap(headings), root do
        if h.first <= row then
            while #stack > 0 and stack[#stack].level >= h.level do
                table.remove(stack)
            end
            table.insert(stack, h)
            include_heading = row < h.body
        else
            local selected = stack[#stack - count + 1]
            if not selected or h.level <= selected.level then
                stop = h.first
                break
            end
        end
    end
    local selected = stack[#stack - count + 1]
    if count > 1 and not selected then
        return nil, 'No such parent section'
    end
    -- Before the first heading (or without headings), start at the first line.
    local start = selected and (include_heading and selected.first or selected.body) or 0
    local lines = vim.api.nvim_buf_get_lines(buf, start, stop, false)
    local first, last = 1, #lines
    while first <= last and lines[first]:match('^%s*$') do
        first = first + 1
    end
    while last >= first and lines[last]:match('^%s*$') do
        last = last - 1
    end
    if first > last then
        return nil, 'This section is empty'
    end
    return table.concat(lines, '\n', first, last)
end
