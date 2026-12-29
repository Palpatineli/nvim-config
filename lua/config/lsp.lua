-- Prefer dedicated Linux tools to Windows shims on WSL.
local tools = vim.fn.expand('~/.local/share/nvim-tools/node_modules/.bin')
if vim.fn.isdirectory(tools) == 1 then
    vim.env.PATH = tools .. ':' .. vim.env.PATH
end
local servers = {
    basedpyright = 'basedpyright-langserver',
    clangd = 'clangd',
    jsonls = 'vscode-json-language-server',
    lua_ls = 'lua-language-server',
    marksman = 'marksman',
    ruff = 'ruff',
    rust_analyzer = 'rust-analyzer',
    vtsls = 'vtsls',
    yamlls = 'yaml-language-server',
}
vim.lsp.config('*', { capabilities = require('blink.cmp').get_lsp_capabilities() })
vim.lsp.config('clangd', { cmd = { 'clangd', '--background-index', '--clang-tidy' } })
vim.lsp.config('jsonls', {
    settings = {
        json = {
            schemas = {
                {
                    fileMatch = { '__provenance.json' },
                    url = vim.uri_from_fname(vim.fn.expand('~/.templates/schemas/ProvenanceSchema.json')),
                },
            },
        },
    },
})
vim.lsp.config('yamlls', { settings = { yaml = { format = { enable = true, singleQuote = true } } } })
vim.lsp.config('lua_ls', {
    cmd = {
        'lua-language-server',
        '--logpath=' .. vim.fn.stdpath('cache') .. '/lua_ls',
        '--metapath=' .. vim.fn.stdpath('cache') .. '/lua_ls/meta',
    },
    settings = {
        Lua = {
            runtime = { version = 'LuaJIT' },
            diagnostics = { globals = { 'vim' } },
            workspace = { library = { vim.env.VIMRUNTIME } },
            telemetry = { enable = false },
        },
    },
})
vim.lsp.config('basedpyright', {
    settings = {
        basedpyright = {
            disableOrganizeImports = true,
            analysis = { diagnosticMode = 'openFilesOnly' },
        },
    },
})

vim.api.nvim_create_autocmd('LspAttach', {
    callback = function(ev)
        local client = vim.lsp.get_client_by_id(ev.data.client_id)
        if client and client.name == 'clangd' then
            vim.keymap.set(
                'n',
                '<F4>',
                '<cmd>LspClangdSwitchSourceHeader<cr>',
                { buffer = ev.buf, desc = 'Switch source/header' }
            )
        end
    end,
})
for server, exe in pairs(servers) do
    if vim.fn.executable(exe) == 1 then
        vim.lsp.enable(server)
    end
end

vim.api.nvim_create_user_command('ConfigHealth', function()
    local missing = {}
    local function check(exe)
        if vim.fn.executable(exe) == 0 then
            table.insert(missing, exe)
        end
    end
    for _, exe in pairs(servers) do
        check(exe)
    end
    for _, exe in ipairs({ 'tree-sitter', 'cc', 'stylua', 'ipython', 'codex' }) do
        check(exe)
    end
    if vim.fn.executable('prettier') + vim.fn.executable('prettierd') == 0 then
        check('prettier')
    end
    for _, lang in ipairs(require('config.parsers')) do
        if not vim.treesitter.language.add(lang) then
            table.insert(missing, 'parser/' .. lang)
        end
    end
    table.sort(missing)
    print(#missing == 0 and 'All tools found' or 'Missing: ' .. table.concat(missing, ', '))
end, {})
