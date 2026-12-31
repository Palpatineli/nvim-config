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
assert(vim.fn.maparg(';cl', 'n', false, true).buffer == 1)
local section = require('util.markdown_section')
local function document(lines)
    vim.api.nvim_buf_set_lines(0, 0, -1, false, lines)
end
document({ 'Intro', '', '# Parent', '### Child', '', 'Body', '#### Nested', 'Text', '### Next' })
assert(section(0, 0, 1) == 'Intro')
assert(section(0, 3, 1) == '### Child\n\nBody\n#### Nested\nText')
assert(section(0, 5, 1) == 'Body\n#### Nested\nText')
assert(section(0, 7, 2) == 'Body\n#### Nested\nText')
assert(section(0, 6, 2) == '### Child\n\nBody\n#### Nested\nText')
assert(section(0, 7, 4) == nil)
document({ 'Title', '=====', '', 'Body', '', 'Sub', '---', '', '```python', '# Comment', '```', '# Next' })
assert(section(0, 9, 1) == '```python\n# Comment\n```')
assert(section(0, 6, 1) == 'Sub\n---\n\n```python\n# Comment\n```')
document({ 'Plain', '', '  Indented' })
assert(section(0, 1, 1) == 'Plain\n\n  Indented')
vim.bo.ft = 'json'
assert(vim.fn.maparg(';cl', 'n') == '')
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

local function mapped(key, mode)
    return vim.fn.maparg(key, mode or 'n', false, true).lhs ~= nil
end

for _, key in ipairs({
    ';j',
    ';k',
    ';cu',
    ';cd',
    ';cU',
    ';cD',
    ';cL',
    '<Space>d',
    '<Space>D',
    '<Space>O',
    '<Space>y',
    '<Space>p',
}) do
    assert(not mapped(key), 'Unexpected mapping: ' .. key)
end
for _, key in ipairs({ ';b', ';f', ';cc', ';c<CR>', '<Space>g', '<Space>o', '<Space>x', '<Space>w' }) do
    assert(mapped(key), 'Missing mapping: ' .. key)
end
assert(mapped(';f', 'x') and mapped(';c<CR>', 'x'))
for _, key in ipairs({ '<M-PageUp>', '<M-PageDown>' }) do
    assert(mapped(key) and mapped(key, 'i'))
end

-- Headless Neovim needs an explicit tabline render. Force overflow to check
-- that positions refer to the whole buffer list even on a narrow screen.
vim.o.columns = 48
for i = 1, 11 do
    vim.cmd.enew({ bang = true })
    vim.api.nvim_buf_set_name(0, vim.fn.tempname() .. '-buffer-' .. i)
end
vim.fn.eval('v:lua.nvim_bufferline()')
local order = require('bufferline').get_elements().elements
assert(#order >= 11)
for i = 1, 9 do
    vim.api.nvim_feedkeys(';' .. i, 'mx', false)
    assert(vim.api.nvim_get_current_buf() == order[i].id, 'Wrong buffer at ' .. i)
    vim.fn.eval('v:lua.nvim_bufferline()')
end
print('Checked shortcut cleanup, Codex paging bindings and buffer positions 1–9')
