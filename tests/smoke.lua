for _, name in ipairs({
    'basedpyright',
    'ruff',
    'clangd',
    'jsonls',
    'lua_ls',
    'marksman',
    'rust_analyzer',
    'vtsls',
    'yamlls',
}) do
    vim.lsp.enable(name, false)
end
local examples = {
    lua = 'local function hello() end',
    markdown = '# Foo',
    python = 'def foo(): pass',
    sh = 'foo() { true; }',
    c = 'void foo() {}',
    cpp = 'class Foo {};',
    rust = 'fn foo() {}',
    typescript = 'function foo() {}',
    typescriptreact = 'function foo() {}',
    javascript = 'function foo() {}',
    javascriptreact = 'function foo() {}',
    json = '{"foo":1}',
    jsonc = '{"foo":1}',
    yaml = 'foo: 1',
    html = '<html><body>foo</body></html>',
    toml = '[foo]',
    typst = '= Foo',
    r = 'foo <- function() {}',
    make = 'foo: bar',
    tex = '\\section{foo}',
    scala = 'class Foo {}',
    cmake = 'function(foo)\nendfunction()',
    mscgen = 'a=>b;',
    mermaid = 'subgraph Foo',
    dot = 'digraph Foo { a -> b }',
    pyrex = 'cdef int foo():',
    rnoweb = '<<foo>>=',
    dockerfile = 'FROM alpine',
    haskell = 'foo :: Int',
}
assert(vim.filetype.match({ filename = 'notes.txt' }) == 'markdown')
assert(vim.filetype.match({ filename = 'CMakeLists.txt' }) == 'cmake')
vim.bo.ft = 'markdown'
assert(vim.fn.maparg(';z', 'n', false, true).buffer == 1)
vim.bo.ft = 'json'
assert(vim.fn.maparg(';z', 'n') == '')
assert(vim.fn.maparg('<F5>', 'n', false, true).buffer == 1)
vim.bo.ft = 'text'
assert(vim.fn.maparg('<F5>', 'n') == '')
local aerial = require('aerial')
local tested = 0
for ft, ex in pairs(examples) do
    vim.cmd.enew({ bang = true })
    vim.api.nvim_buf_set_lines(0, 0, -1, false, vim.split(ex, '\n'))
    vim.bo.ft = ft
    aerial.sync_load()
    assert(
        vim.wait(1000, function()
            return aerial.num_symbols() > 0
        end),
        'Missing outline for ' .. ft
    )
    tested = tested + 1
end
print(('Checked filetype mappings and %d standalone outlines'):format(tested))
