local M = {}
local pending = 0

function M.run(action)
    local trouble = require('trouble')
    pending = pending + 1
    local id = pending
    if action == 'toggle' then
        if trouble.is_open('symbols') then
            return trouble.close('symbols')
        end
        if package.loaded.aerial and require('aerial').is_open() then
            return require('aerial').close()
        end
    end

    local buf, win = vim.api.nvim_get_current_buf(), vim.api.nvim_get_current_win()
    local function show(items)
        if
            id ~= pending
            or win ~= vim.api.nvim_get_current_win()
            or buf ~= vim.api.nvim_get_current_buf()
        then
            return
        end
        pending = pending + 1
        -- Match Trouble's actual mode filter, including symbol kinds hidden by default.
        local opts = require('trouble.config').get('symbols')
        local visible = require('trouble.filter').filter(items, opts.filter, { opts = opts })
        if #visible > 0 then
            if action == 'picker' then
                return Snacks.picker.lsp_symbols()
            end
            if action == 'toggle' then
                return trouble.open('symbols')
            end
            return trouble[action]({ mode = 'symbols', jump = true })
        end
        local aerial = require('aerial')
        if action == 'picker' then
            return aerial.nav_toggle()
        end
        if action == 'toggle' then
            return aerial.open({ focus = false })
        end
        aerial[action]()
    end

    if #vim.lsp.get_clients({ bufnr = buf, method = 'textDocument/documentSymbol' }) == 0 then
        return show({})
    end
    -- Reuse Trouble's symbol cache. Ignore late results after another request or window change.
    vim.defer_fn(function()
        show({})
    end, 2000)
    require('trouble.sources.lsp').get.document_symbols(show)
end

return M
