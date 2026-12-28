local lsp_zero = require('lsp-zero')

-- auto format on save / write
vim.api.nvim_create_augroup("AutoFormat", {})
vim.api.nvim_create_autocmd(
    "BufWritePost",
    {
        pattern = { "*.rs", "*.lua", "*.go", "*.ts", "*.cpp", "*.h", "*.ts", "*.js", "*.html", "*.css" },
        group = "AutoFormat",
        callback = function()
            vim.lsp.buf.format()
        end,
    }
)

lsp_zero.on_attach(function(client, bufnr)
    -- see :help lsp-zero-keybindings
    -- to learn the available actions
    lsp_zero.default_keymaps({ buffer = bufnr })
end)

-- vim.lsp.config.rust_analyzer = {
--     settings = {
--         ["rust-analyzer"] = {
--             check = {
--                 command = "clippy",
--                 extraArgs = { "--", "-W", "clippy::all" },
--             },
--         },
--     },
-- }

--- if you want to know more about lsp-zero and mason.nvim
--- read this: https://github.com/VonHeikemen/lsp-zero.nvim/blob/v3.x/doc/md/guides/integrate-with-mason-nvim.md
require('mason').setup({})
require('mason-lspconfig').setup({
    ensure_installed = { "gopls", "pylsp", "lua_ls", "rust_analyzer", "html" }, -- clangd removed
    automatic_enable = {
        exclude = {
            "ltex_plus",
            "ltex",
        }
    }
})


local function dummy_commands(names)
    local t = {}
    for _, name in ipairs(names) do
        t["\\" .. name] = "dummy"
    end
    return t
end

vim.lsp.config.ltex_plus = {
    on_attach = function(client, bufnr)
        require("ltex_extra").setup {
            load_langs = { "en-US", "en-GB", "sv", "de" },
            path = vim.fn.expand('~') .. '/.local/share/ltex',
        }
    end,
    settings = {
        ltex = {
            disabledRules = {
                ['en-US'] = { 'PROFANITY' },
                ['en-GB'] = { 'PROFANITY' },
                ['sv'] = { 'PROFANITY' },
                ['de'] = { 'PROFANITY' },
            },
            latex = {
                ignoredEnvironments = {
                    "figure",
                    "pcvstack",
                    "procedure",
                    "pcb",
                    "pcheme",
                },
                commands = vim.tbl_extend("force",
                    dummy_commands({
                        -- algorithms
                        "setup", "keygen", "kg", "sign", "eval", "verify", "ver",
                        -- schemes/notions
                        "con", "whuf", "MKHSprimitive", "mkhs", "mklhs",
                        "HUFCMA", "wHUFCMA", "EXP", "coCDH", "dlog",
                        -- parties
                        "adv", "reduction", "challenger", "reductioncoCDH",
                        -- text abbreviations
                        "etal", "eg", "ie", "myparse",
                        "Aa", "Cc",
                    }), {
                        -- cryptocode commands with arguments
                        ["\\procedure[]{}{}"] = "ignore",
                        ["\\pcalgostyle{}"] = "ignore",
                    }
                ),
            },
        },
    },
}
vim.lsp.enable('ltex_plus')

-- Show diagnostic of current line with <leader> + D + I
vim.keymap.set(
    "n",
    "<leader>di",
    function() vim.diagnostic.open_float() end,
    { desc = "LSP: Show Line Diagnostics" }
)

-- Show references of where used
vim.keymap.set(
    "n",
    "<leader>gr",
    function() vim.diagnostic.open_float() end,
    { desc = "LSP: Show Line Diagnostics" }
)

-- Jump to next diagnostic with g + [ or g + ]
vim.keymap.set("n", "g]", vim.diagnostic.goto_next)
vim.keymap.set("n", "g[", vim.diagnostic.goto_prev)

-- ### Custom cmp configs: ###
local cmp = require('cmp')
local ls = require('luasnip')
local cmp_action = require('lsp-zero').cmp_action()

-- Accept the highlighted completion, or the top one if none is highlighted
-- (Ctrl-y; Ctrl-k/Ctrl-Tab does the same in luasnip.lua).
local function accept_top(fallback)
    if cmp.visible() then
        if not cmp.get_selected_entry() then
            cmp.select_next_item({ behavior = cmp.SelectBehavior.Select })
        end
        cmp.confirm({ select = true })
    else
        fallback()
    end
end

cmp.setup({
    mapping = {
        -- Tab: never accepts completions. Expands/jumps to the next snippet
        -- placeholder, else steps over a closing bracket/quote, else inserts a tab.
        ['<Tab>'] = cmp.mapping(function(fallback)
            if ls.expand_or_jumpable() then
                ls.expand_or_jump()
            else
                local col = vim.api.nvim_win_get_cursor(0)[2]
                local next_char = vim.api.nvim_get_current_line():sub(col + 1, col + 1)
                if next_char:match("[%)%]}>\"'`$|]") then
                    vim.api.nvim_win_set_cursor(0, { vim.fn.line("."), col + 1 })
                else
                    fallback()
                end
            end
        end, { 'i', 's' }),

        -- Completion menu: Ctrl-y (or Ctrl-Tab) accepts, Ctrl-n/Ctrl-p select, Ctrl-e closes,
        -- Ctrl-Space opens it manually.
        -- Ctrl-y: if nothing is highlighted, highlight the top item first (the same
        -- as Ctrl-n), then accept. Never falls through to Vim's built-in Ctrl-y
        -- (copy the character above) while the menu is open.
        ['<C-y>'] = cmp.mapping(accept_top, { 'i', 's' }),
        ['<C-n>'] = cmp.mapping.select_next_item(),
        ['<C-p>'] = cmp.mapping.select_prev_item(),
        ['<C-e>'] = cmp.mapping.abort(),
        ['<C-Space>'] = cmp.mapping.complete(),

        -- Shift-Tab: jump backward in snippet
        ['<S-Tab>'] = cmp.mapping(function(fallback)
            if ls.jumpable(-1) then
                ls.jump(-1)
            else
                fallback()
            end
        end, { 'i', 's' }),
    },
    snippet = {
        expand = function(args)
            ls.lsp_expand(args.body)
        end,
    },
    sources = {
        { name = 'nvim_lsp' },
        { name = 'luasnip' },
        { name = "vimtex" },
        { name = "calc" },
        -- more sources
    },
    experimental = {
        ghost_text = true,
    },
})

-- Lua
vim.lsp.config.lua_ls = {
    settings = {
        Lua = {
            diagnostics = {
                globals = { 'vim' }
            }
        }
    }
}
vim.lsp.enable('lua_ls')

vim.lsp.config.clangd = {
    cmd = { "clangd" }, -- assumes clangd is on your PATH; use full path e.g. "/usr/bin/clangd" if not
}
vim.lsp.enable('clangd')
