return {
    'nvim-treesitter/nvim-treesitter',
    lazy = false,
    build = ':TSUpdate',
    config = function()
        local ts = require('nvim-treesitter')
        vim.api.nvim_create_user_command('InstallParsers', function()
            ts.install(require('config.parsers'))
        end, {})
        vim.api.nvim_create_autocmd('FileType', {
            callback = function(ev)
                local lang = vim.treesitter.language.get_lang(ev.match)
                if not lang or not vim.treesitter.language.add(lang) then
                    return
                end
                vim.treesitter.start(ev.buf, lang)
                if vim.treesitter.query.get(lang, 'folds') then
                    vim.wo.foldmethod = 'expr'
                    vim.wo.foldexpr = 'v:lua.vim.treesitter.foldexpr()'
                    vim.wo.foldlevel = 99
                end
                if vim.treesitter.query.get(lang, 'indents') then
                    vim.bo[ev.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
                end
            end,
        })
    end,
}
