local M = {}
local target

-- A manually selected shell can outlive the Codex process running inside it.
local function codex_process(pid, depth)
    local proc = vim.api.nvim_get_proc(pid)
    if type(proc) ~= 'table' or not proc.name then
        return
    end
    local name = vim.fs.basename((proc.name:gsub('\\', '/'))):lower():gsub('%.exe$', '')
    if name == 'codex' or name:match('^codex%-') then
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

local function detect(pid, depth)
    local ok, found = pcall(codex_process, pid, depth)
    if ok then
        return found
    end
end

local function valid()
    return target
        and vim.api.nvim_buf_is_valid(target.buf)
        and vim.bo[target.buf].channel == target.job
        and vim.fn.jobwait({ target.job }, 0)[1] == -1
        and (not target.pid or detect(target.pid, 0))
end

function M.attach()
    if vim.bo.buftype ~= 'terminal' then
        return vim.notify('Select the Codex terminal first', vim.log.levels.WARN)
    end
    local job = vim.bo.channel
    if job == 0 or vim.fn.jobwait({ job }, 0)[1] ~= -1 then
        return vim.notify('This terminal has exited', vim.log.levels.WARN)
    end
    -- Windows child processes may be invisible to Neovim under WSL.
    local pid = detect(vim.fn.jobpid(job), 5)
    if
        not pid
        and vim.fn.confirm(
                'Cannot verify Codex. Is Codex running in this terminal?\nDetach with ;cx before returning to the shell.',
                '&Cancel\n&Attach',
                1
            )
            ~= 2
    then
        return
    end
    target = { buf = vim.api.nvim_get_current_buf(), job = job, pid = pid, manual = not pid }
    vim.notify('Codex terminal selected')
end

function M.toggle()
    if valid() then
        local win = vim.fn.bufwinid(target.buf)
        if win ~= -1 then
            return vim.api.nvim_win_hide(win)
        end
        vim.cmd('botright vertical sbuffer ' .. target.buf)
        return vim.cmd.startinsert()
    end
    if vim.fn.executable('codex') == 0 then
        return vim.notify('Codex CLI is missing', vim.log.levels.ERROR)
    end
    local cwd = vim.fs.root(0, '.git') or vim.fn.getcwd()
    vim.cmd('botright vnew')
    local job = vim.fn.jobstart({ 'codex', 'resume' }, { term = true, cwd = cwd })
    if job > 0 then
        vim.bo.bufhidden = 'hide'
        target = { buf = vim.api.nvim_get_current_buf(), job = job }
        vim.cmd.startinsert()
    end
end

local function send(data)
    if not valid() then
        return vim.notify('Open Codex with ;cc or select its terminal with ;ca', vim.log.levels.WARN)
    end
    if target.manual and vim.fn.bufwinid(target.buf) == -1 then
        return vim.notify('Show the manually selected terminal with ;cc first', vim.log.levels.WARN)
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

function M.paste_section()
    local text, err = require('util.markdown_section')(0, vim.api.nvim_win_get_cursor(0)[1] - 1, vim.v.count1)
    if not text then
        return vim.notify(err, vim.log.levels.INFO)
    end
    paste(text)
end

function M.setup()
    local function map(key, fn, desc, mode)
        vim.keymap.set(mode or 'n', '<leader>c' .. key, fn, { desc = 'Codex: ' .. desc })
    end
    map('a', M.attach, 'Select this terminal')
    map('x', function()
        target = nil
        vim.notify('Codex terminal detached')
    end, 'Detach terminal')
    map('c', M.toggle, 'Toggle terminal or pick a session')
    map('n', function()
        vim.cmd.enew()
        vim.bo.buftype = 'nofile'
        vim.bo.bufhidden = 'hide'
        vim.bo.filetype = 'markdown'
    end, 'New prompt')
    map('b', function()
        paste(table.concat(vim.api.nvim_buf_get_lines(0, 0, -1, false), '\n'))
    end, 'Paste buffer')
    map('s', function()
        local lines = vim.fn.getregion(
            vim.fn.getpos('v'),
            vim.fn.getpos('.'),
            { type = vim.fn.mode(), exclusive = vim.o.selection == 'exclusive' }
        )
        paste(table.concat(lines, '\n'))
    end, 'Paste selection', 'x')
    map('<CR>', function()
        send('\r')
    end, 'Submit prompt', { 'n', 'x' })
    for key, sequence in pairs({ PageUp = '\27[5~', PageDown = '\27[6~' }) do
        vim.keymap.set({ 'n', 'i' }, '<M-' .. key .. '>', function()
            send(sequence)
        end, { desc = 'Codex: ' .. key })
    end
end
return M
