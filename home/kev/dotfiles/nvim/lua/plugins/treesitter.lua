local parsers = { 'bash', 'c', 'diff', 'html', 'lua', 'luadoc', 'markdown', 'markdown_inline', 'query', 'vim', 'vimdoc', 'regex', 'go', 'gitignore', 'json', 'python', 'sql', 'dockerfile' }

return {
    'nvim-treesitter/nvim-treesitter',
    branch = 'main',
    lazy = false, -- das Plugin unterstützt kein Lazy-Loading
    build = ':TSUpdate',
    config = function()
        local ts = require 'nvim-treesitter'
        ts.setup {}
        ts.install(parsers) -- asynchron, no-op für bereits installierte Parser

        -- Ersetzt auto_install, highlight und indent des alten master-Branches:
        -- pro Dateityp Highlighting starten und fehlende Parser nachinstallieren.
        vim.api.nvim_create_autocmd('FileType', {
            callback = function(args)
                local lang = vim.treesitter.language.get_lang(args.match)
                if not lang then
                    return
                end
                if vim.list_contains(ts.get_available(), lang) and not vim.list_contains(ts.get_installed(), lang) then
                    ts.install { lang }
                end
                if pcall(vim.treesitter.start, args.buf, lang) and lang ~= 'ruby' then
                    vim.bo[args.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
                end
            end,
        })
    end,
}
