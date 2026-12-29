-- Filetype changes can reuse a buffer. Undo our maps along with the stock ftplugin.
return function(mode, key, rhs, opts)
    opts = opts or {}
    opts.buffer = true
    vim.keymap.set(mode, key, rhs, opts)
    local undo = ('silent! %sunmap <buffer> %s'):format(mode, key)
    vim.b.undo_ftplugin = vim.b.undo_ftplugin and (vim.b.undo_ftplugin .. '|' .. undo) or undo
end
