local M = {}
local target

-- A manually selected shell can outlive the Codex process running inside it.
local function codex_process(pid, depth)
    local proc = vim.api.nvim_get_proc(pid)
    if not proc then
        return
    end
    if proc.name == 'codex' or proc.name:match('^codex%-') then
        return pid
    end
    if depth > 0 then
        for _, child in ipairs(vim.api.nvim_get_proc_children(pid)) do
            local found = codex_process(child, depth - 1)
            if found then
                return found
            end
        end
    end
end

local function valid()
    return target
        and vim.api.nvim_buf_is_valid(target.buf)
        and vim.bo[target.buf].channel == target.job
        and vim.fn.jobwait({ target.job }, 0)[1] == -1
        and (not target.pid or codex_process(target.pid, 0))
end

function M.attach()
    if vim.bo.buftype ~= 'terminal' then
        return vim.notify('Select the Codex terminal first', vim.log.levels.WARN)
    end
    local pid = codex_process(vim.fn.jobpid(vim.bo.channel), 3)
    if not pid then
        return vim.notify('No running Codex process in this terminal', vim.log.levels.WARN)
    end
    target = { buf = vim.api.nvim_get_current_buf(), job = vim.bo.channel, pid = pid }
    vim.notify('Codex terminal selected')
end

function M.toggle()
    if valid() then
        local win = vim.fn.bufwinid(target.buf)
        if win ~= -1 then
            return vim.api.nvim_win_hide(win)
        end
        return vim.cmd('botright vertical sbuffer ' .. target.buf)
    end
    if vim.fn.executable('codex') == 0 then
        return vim.notify('Codex CLI is missing', vim.log.levels.ERROR)
    end
    local cwd = vim.fs.root(0, '.git') or vim.fn.getcwd()
    vim.cmd('botright vnew')
    local job = vim.fn.jobstart({ 'codex' }, { term = true, cwd = cwd })
    if job > 0 then
        vim.bo.bufhidden = 'hide'
        target = { buf = vim.api.nvim_get_current_buf(), job = job }
    end
end

local function send(data)
    if not valid() then
        return vim.notify('Open Codex with ;cc or select its terminal with ;ca', vim.log.levels.WARN)
    end
    vim.api.nvim_chan_send(target.job, data)
end

local function paste(text)
    if text == '' then
        return
    end
    if text:find('[%z\1-\8\11-\31\127]') then
        return vim.notify('Refusing terminal control characters', vim.log.levels.ERROR)
    end
    send('\27[200~' .. text .. '\27[201~')
end

local function scroll(key)
    if not valid() then
        return vim.notify('No active Codex terminal')
    end
    local win = vim.fn.bufwinid(target.buf)
    if win == -1 then
        return vim.notify('Show the Codex split with ;cc first')
    end
    vim.api.nvim_win_call(win, function()
        vim.cmd.normal({ args = { key }, bang = true })
    end)
end

function M.setup()
    local function map(key, fn, desc, mode)
        vim.keymap.set(mode or 'n', '<leader>c' .. key, fn, { desc = 'Codex: ' .. desc })
    end
    map('a', M.attach, 'Select this terminal')
    map('c', M.toggle, 'Toggle terminal')
    map('n', function()
        vim.cmd.enew()
        vim.bo.buftype = 'nofile'
        vim.bo.bufhidden = 'hide'
        vim.bo.filetype = 'markdown'
    end, 'New prompt')
    map('b', function()
        paste(table.concat(vim.api.nvim_buf_get_lines(0, 0, -1, false), '\n'))
    end, 'Paste buffer')
    map('l', function()
        paste(vim.api.nvim_get_current_line())
    end, 'Paste line')
    map('f', function()
        paste(vim.api.nvim_buf_get_name(0))
    end, 'Paste path')
    map('s', function()
        local lines = vim.fn.getregion(
            vim.fn.getpos('v'),
            vim.fn.getpos('.'),
            { type = vim.fn.mode(), exclusive = vim.o.selection == 'exclusive' }
        )
        paste(table.concat(lines, '\n'))
    end, 'Paste selection', 'x')
    map('U', function()
        scroll('\2')
    end, 'Page up in terminal history')
    map('D', function()
        scroll('\6')
    end, 'Page down in terminal history')
    map('t', function()
        send('\20')
    end, 'Toggle transcript')
    map('<CR>', function()
        send('\r')
    end, 'Submit prompt')
    for _, key in ipairs({ { 'u', 'PageUp', '\27[5~' }, { 'd', 'PageDown', '\27[6~' } }) do
        local function page()
            send(key[3])
        end
        map(key[1], page, key[2])
        vim.keymap.set({ 'n', 'i' }, '<M-' .. key[2] .. '>', page, { desc = 'Codex: ' .. key[2] })
    end
end
return M
