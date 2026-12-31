local function context()
    if package.loaded.aerial and require('aerial').is_open() then
        local path = require('aerial').get_location(false)
        return path[#path] and path[#path].name or ''
    end
    local node = vim.treesitter.get_node()
    while node do
        if node:type():match('function') or node:type():match('class') or node:type():match('method') then
            local name = node:field('name')[1]
            if name then
                return vim.treesitter.get_node_text(name, 0)
            end
        end
        node = node:parent()
    end
    return ''
end

return {
    {
        'akinsho/bufferline.nvim',
        config = function()
            local bufferline = require('bufferline')
            bufferline.setup({
                options = {
                    numbers = 'ordinal',
                    separator_style = 'slant',
                    show_close_icon = false,
                    show_buffer_icons = false,
                    show_buffer_close_icons = false,
                    enforce_regular_tabs = true,
                },
            })
            for index = 1, 9 do
                vim.keymap.set('n', '<leader>' .. index, function()
                    -- Use the full order even when the tabline is clipped. An absent
                    -- slot should do nothing instead of jumping to the last buffer.
                    local item = bufferline.get_elements().elements[index]
                    if item then
                        vim.api.nvim_set_current_buf(item.id)
                    end
                end, { desc = 'Buffer ' .. index })
            end
            vim.keymap.set('n', '<leader>b', function()
                Snacks.picker.buffers()
            end, { desc = 'Find buffer' })
        end,
    },
    {
        'nvim-lualine/lualine.nvim',
        dependencies = { 'catppuccin/nvim' },
        config = function()
            local frappe = require('catppuccin.palettes').get_palette('frappe')
            require('lualine').setup({
                options = {
                    icons_enabled = true,
                    theme = 'auto',
                    component_separators = { left = '', right = '' },
                    section_separators = { left = '', right = '' },
                    globalstatus = true,
                },
                sections = {
                    lualine_a = { 'mode' },
                    lualine_b = {
                        {
                            'branch',
                            color = { bg = frappe.base, fg = frappe.text },
                        },
                        'diff',
                        { 'filename', file_status = true, path = 1 },
                    },
                    lualine_c = {
                        {
                            'diagnostics',
                            sources = { 'nvim_diagnostic' },
                            sections = { 'error', 'warn', 'info' },
                            always_visible = true,
                            symbols = { error = 'E', warn = 'W', info = 'I', hint = 'H' },
                        },
                    },
                    lualine_x = { context, 'location' },
                    lualine_y = { { 'filetype', color = { bg = frappe.base } } },
                    lualine_z = { 'progress' },
                },
            })
        end,
    },
}
