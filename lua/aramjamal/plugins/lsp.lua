-- LSP (lsp-zero v3 + mason), completion (nvim-cmp), snippets (LuaSnip), formatting
-- (conform), treesitter and code actions.
return {
    {
        "VonHeikemen/lsp-zero.nvim",
        branch = "v3.x",
        dependencies = {
            "williamboman/mason.nvim",
            "williamboman/mason-lspconfig.nvim",
            "neovim/nvim-lspconfig",
            "hrsh7th/nvim-cmp",
            "hrsh7th/cmp-nvim-lsp",
            "L3MON4D3/LuaSnip",
            "barreiroleo/ltex-extra.nvim",
        },
        config = function()
            local lsp_zero = require("lsp-zero")

            -- auto format on save / write
            vim.api.nvim_create_augroup("AutoFormat", {})
            vim.api.nvim_create_autocmd("BufWritePost", {
                pattern = { "*.rs", "*.lua", "*.go", "*.ts", "*.cpp", "*.h", "*.ts", "*.js", "*.html", "*.css" },
                group = "AutoFormat",
                callback = function()
                    vim.lsp.buf.format()
                end,
            })

            lsp_zero.on_attach(function(client, bufnr)
                -- see :help lsp-zero-keybindings
                lsp_zero.default_keymaps({ buffer = bufnr })
            end)

            require("mason").setup({})
            require("mason-lspconfig").setup({
                ensure_installed = { "gopls", "pylsp", "lua_ls", "rust_analyzer", "html" }, -- clangd removed
                automatic_enable = {
                    exclude = {
                        "ltex_plus",
                        "ltex",
                    },
                },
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
                    require("ltex_extra").setup({
                        load_langs = { "en-US", "en-GB", "sv", "de" },
                        path = vim.fn.expand("~") .. "/.local/share/ltex",
                    })
                end,
                settings = {
                    ltex = {
                        disabledRules = {
                            ["en-US"] = { "PROFANITY" },
                            ["en-GB"] = { "PROFANITY" },
                            ["sv"] = { "PROFANITY" },
                            ["de"] = { "PROFANITY" },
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
            vim.lsp.enable("ltex_plus")

            -- Show diagnostic of current line
            vim.keymap.set("n", "<leader>di", function() vim.diagnostic.open_float() end,
                { desc = "LSP: Show Line Diagnostics" })
            vim.keymap.set("n", "<leader>gr", function() vim.diagnostic.open_float() end,
                { desc = "LSP: Show Line Diagnostics" })

            -- Jump to next/previous diagnostic with g] / g[
            vim.keymap.set("n", "g]", vim.diagnostic.goto_next)
            vim.keymap.set("n", "g[", vim.diagnostic.goto_prev)

            -- ### Custom cmp configs: ###
            local cmp = require("cmp")
            local ls = require("luasnip")

            -- Accept the highlighted completion, or the top one if none is highlighted
            -- (Ctrl-y; Ctrl-k/Ctrl-Tab does the same, see LuaSnip below).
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
                    -- Tab: never accepts completions and never expands snippets (Ctrl-Tab /
                    -- Ctrl-k does those). Jumps to the next placeholder of the snippet the
                    -- cursor is in, else steps over a closing bracket/quote, else inserts a tab.
                    ["<Tab>"] = cmp.mapping(function(fallback)
                        if ls.locally_jumpable(1) then
                            ls.jump(1)
                        else
                            local col = vim.api.nvim_win_get_cursor(0)[2]
                            local next_char = vim.api.nvim_get_current_line():sub(col + 1, col + 1)
                            if next_char:match("[%)%]}>\"'`$|]") then
                                vim.api.nvim_win_set_cursor(0, { vim.fn.line("."), col + 1 })
                            else
                                fallback()
                            end
                        end
                    end, { "i", "s" }),

                    -- Completion menu: Ctrl-y (or Ctrl-Tab) accepts, Ctrl-n/Ctrl-p select,
                    -- Ctrl-e closes, Ctrl-Space opens it manually. Ctrl-y highlights the top
                    -- item first if nothing is highlighted, then accepts.
                    ["<C-y>"] = cmp.mapping(accept_top, { "i", "s" }),
                    ["<C-n>"] = cmp.mapping.select_next_item(),
                    ["<C-p>"] = cmp.mapping.select_prev_item(),
                    ["<C-e>"] = cmp.mapping.abort(),
                    ["<C-Space>"] = cmp.mapping.complete(),

                    -- Shift-Tab: jump backward in snippet
                    ["<S-Tab>"] = cmp.mapping(function(fallback)
                        if ls.locally_jumpable(-1) then
                            ls.jump(-1)
                        else
                            fallback()
                        end
                    end, { "i", "s" }),
                },
                snippet = {
                    expand = function(args)
                        ls.lsp_expand(args.body)
                    end,
                },
                sources = {
                    { name = "nvim_lsp" },
                    { name = "luasnip" },
                    { name = "vimtex" },
                    { name = "calc" },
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
                            globals = { "vim" },
                        },
                    },
                },
            }
            vim.lsp.enable("lua_ls")

            vim.lsp.config.clangd = {
                cmd = { "clangd" },
            }
            vim.lsp.enable("clangd")
        end,
    },

    "williamboman/mason.nvim",
    "tamago324/nlsp-settings.nvim",

    -- completion sources
    "hrsh7th/cmp-nvim-lsp",
    "saadparwaiz1/cmp_luasnip",
    "micangl/cmp-vimtex",
    "hrsh7th/cmp-calc",

    {
        "L3MON4D3/LuaSnip",
        version = "v2.*",
        build = "make install_jsregexp",
        dependencies = { "rafamadriz/friendly-snippets" },
        config = function()
            local ls = require("luasnip")

            ls.setup({
                enable_autosnippets = true,
            })

            require("luasnip.loaders.from_lua").load({ paths = vim.fn.stdpath("config") .. "/snippets" })
            require("luasnip.loaders.from_vscode").load({ paths = vim.fn.stdpath("config") .. "/snippets" })
            require("luasnip.loaders.from_vscode").lazy_load()

            -- Ctrl-k (kitty also sends it for Ctrl-Tab, see kitty.conf): with the completion
            -- menu open, accept the highlighted item or the top one; otherwise expand the
            -- snippet or jump to the next placeholder.
            vim.keymap.set("i", "<C-k>", function()
                local cmp = require("cmp")
                if cmp.visible() then
                    if not cmp.get_selected_entry() then
                        cmp.select_next_item({ behavior = cmp.SelectBehavior.Select })
                    end
                    cmp.confirm({ select = true })
                elseif ls.expand_or_jumpable() then
                    ls.expand_or_jump()
                end
            end, { desc = "Accept completion, else expand snippet / jump to next placeholder" })

            -- Jump backwards in snippet placeholders
            vim.keymap.set("i", "<C-j>", function()
                if ls.jumpable(-1) then
                    ls.jump(-1)
                end
            end, { desc = "LuaSnip: Jump to previous placeholder" })
        end,
    },

    {
        "stevearc/conform.nvim",
        config = function()
            require("conform").setup({
                formatters_by_ft = {
                    rust = { "rustfmt", lsp_format = "fallback" },
                    -- Conform will run the first available formatter
                    markdown = { "prettierd", "prettier", stop_after_first = true },
                    c = { "comment_pragma_omp", "clang-format", "uncomment_pragma_omp" },
                    tex = { "tex-fmt" },
                },
                formatters = {
                    comment_pragma_omp = {
                        command = "sed",
                        args = { "-i", "s/#pragma omp/\\/\\/\\/#pragma omp/g", "$FILENAME" },
                        stdin = false, -- modifies the file in place
                    },
                    uncomment_pragma_omp = {
                        command = "sed",
                        args = { "-i", "s/\\/\\/\\/ *#pragma omp/#pragma omp/g", "$FILENAME" },
                        stdin = false,
                    },
                },
            })

            vim.api.nvim_create_autocmd("BufWritePre", {
                pattern = { "*.md", "*.c" },
                callback = function(args)
                    require("conform").format({ bufnr = args.buf })
                end,
            })

            vim.api.nvim_create_user_command("Format", function(args)
                local range = nil
                if args.count ~= -1 then
                    local end_line = vim.api.nvim_buf_get_lines(0, args.line2 - 1, args.line2, true)[1]
                    range = {
                        start = { args.line1, 0 },
                        ["end"] = { args.line2, end_line:len() },
                    }
                end
                require("conform").format({ async = true, lsp_format = "fallback", range = range })
            end, { range = true })
        end,
    },

    {
        "nvim-treesitter/nvim-treesitter",
        branch = "main",
        config = function()
            require("nvim-treesitter").install({
                "cpp", "python", "c", "html", "css", "javascript", "typescript", "lua", "vim",
                "vimdoc", "query", "markdown", "markdown_inline", "java", "latex", "rust",
            })
        end,
    },

    "nfrid/treesitter-utils",

    {
        "rachartier/tiny-code-action.nvim",
        dependencies = {
            "nvim-lua/plenary.nvim",
            "nvim-telescope/telescope.nvim",
            "ibhagwan/fzf-lua",
        },
        event = "LspAttach",
        keys = {
            {
                "<leader>ca",
                function() require("tiny-code-action").code_action() end,
                mode = { "n", "x" },
                desc = "tiny-code-action: Show code actions",
            },
            {
                "<F4>",
                function() require("tiny-code-action").code_action() end,
                mode = { "n", "x" },
                desc = "tiny-code-action: Show code actions",
            },
        },
        config = function()
            require("tiny-code-action").setup({
                picker = {
                    "buffer",
                    opts = {
                        hotkeys = true,                   -- hotkeys (a, b, c, ...) for quick selection
                        hotkeys_mode = "text_diff_based", -- "sequential", "text_based", "text_diff_based"
                        auto_preview = true,              -- automatically preview the selected action
                        auto_accept = true,               -- automatically accept the selected action
                        position = "cursor",
                        winborder = "double",
                    },
                },
            })
        end,
    },

    {
        "sebostien/spin.nvim",
        config = function()
            require("spin").setup({
                check_on_save = true,             -- Run check on file save
                check_on_insert_leave = true,     -- Run check when leaving insert mode
                generate_command = "spin -a",     -- Command to generate verifier
                trail_command = "spin -t -p -l",  -- Command to follow simulation trail
                gcc_command = "gcc -o pan pan.c", -- Command to compile verifier
                on_attach = function(client, bufnr)
                    vim.keymap.set("n", "K", vim.lsp.buf.hover)
                end,
            })
        end,
    },
}
