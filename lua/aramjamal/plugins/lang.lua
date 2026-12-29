-- Languages and documents: LaTeX, Lean, Dafny, notebooks, Markdown preview, math and images
return {
    {
        "lervag/vimtex",
        lazy = false, -- vimtex must not be lazy-loaded
        init = function()
            vim.g.vimtex_view_method = "zathura"
            vim.g.maplocalleader = "_"
            vim.g.vimtex_syntax_conceal_disable = true
        end,
    },

    {
        "Julian/lean.nvim",
        event = { "BufReadPre *.lean", "BufNewFile *.lean" },
        dependencies = {
            "nvim-telescope/telescope.nvim", -- for Lean-specific pickers
            "andymass/vim-matchup",          -- for enhanced % motion behavior
            "andrewradev/switch.vim",        -- for switch support
            "tomtom/tcomment_vim",           -- for commenting
        },
        init = function()
            vim.g.lean_config = {
                mappings = true,
            }
        end,
    },

    "mlr-msft/vim-loves-dafny",

    {
        "ajbucci/ipynb.nvim",
        config = function()
            require("ipynb").setup({})
        end,
    },

    {
        "Thiago4532/mdmath.nvim",
        config = function()
            require("mdmath").setup({})

            local function get_comment_block(cursor)
                local buf_lines = vim.api.nvim_buf_get_lines(0, 0, -1, false)
                local total = #buf_lines

                local function is_comment(lnum)
                    if lnum < 1 or lnum > total then return false end
                    return buf_lines[lnum]:match("^%s*//") ~= nil
                end

                local top = cursor
                while is_comment(top - 1) do
                    top = top - 1
                end

                local bot = cursor
                while is_comment(bot + 1) do
                    bot = bot + 1
                end

                return vim.api.nvim_buf_get_lines(0, top - 1, bot, false)
            end

            local function get_latex_math_block()
                local ok, parser = pcall(vim.treesitter.get_parser, 0, "latex")
                if not ok or not parser then
                    return nil
                end

                local cursor = vim.api.nvim_win_get_cursor(0)
                local row, col = cursor[1] - 1, cursor[2]

                local tree = parser:parse()[1]
                local root = tree:root()

                local target_types = {
                    inline_formula = true,
                    displayed_equation = true,
                    math_environment = true,
                }

                local node = root:named_descendant_for_range(row, col, row, col)
                while node do
                    if target_types[node:type()] then
                        break
                    end
                    node = node:parent()
                end

                if not node then
                    return nil
                end

                local start_row, start_col, end_row, end_col = node:range()
                local lines = vim.api.nvim_buf_get_text(0, start_row, start_col, end_row, end_col, {})

                -- Strip outer delimiters so mdmath/markdown gets clean $ or $$ syntax
                local text = table.concat(lines, "\n")

                local node_type = node:type()
                if node_type == "inline_formula" then
                    -- \(...\)  or  $...$  -> normalize to $...$
                    text = text:gsub("^\\%(", ""):gsub("\\%)$", "")
                    text = text:gsub("^%$", ""):gsub("%$$", "")
                    text = "$" .. text .. "$"
                elseif node_type == "displayed_equation" then
                    -- \[...\]  or  $$...$$  -> normalize to $$...$$
                    text = text:gsub("^\\%[", ""):gsub("\\%]$", "")
                    text = text:gsub("^%$%$", ""):gsub("%$%$$", "")
                    text = "$$" .. text .. "$$"
                elseif node_type == "math_environment" then
                    -- \begin{align}...\end{align} etc -> wrap whole thing in $$ ... $$
                    text = "$$\n" .. text .. "\n$$"
                end

                return vim.split(text, "\n")
            end

            local function show_preview(lines)
                local stripped = vim.tbl_map(function(line)
                    return line:gsub("^%s*///?%s?", "")
                end, lines)

                table.insert(stripped, 1, "")

                local width = math.floor(vim.o.columns * 0.9)
                local height = math.min(#stripped + 2, vim.o.lines - 4)

                local buf = vim.api.nvim_create_buf(false, true)
                vim.api.nvim_buf_set_lines(buf, 0, -1, false, stripped)
                vim.bo[buf].filetype = "markdown"
                vim.bo[buf].bufhidden = "wipe"

                local win = vim.api.nvim_open_win(buf, true, {
                    relative = "editor",
                    width = width,
                    height = height,
                    col = math.floor((vim.o.columns - width) / 2),
                    row = math.floor((vim.o.lines - height) / 2),
                    style = "minimal",
                    border = "rounded",
                    title = " Math Preview ",
                    title_pos = "center",
                })

                vim.api.nvim_win_set_cursor(win, { 1, 0 })

                vim.keymap.set("n", "q", "<cmd>close<cr>", { buffer = buf, silent = true })
                vim.keymap.set("n", "<Esc>", "<cmd>close<cr>", { buffer = buf, silent = true })
            end

            vim.api.nvim_create_user_command("MathPreview", function(opts)
                local lines

                if opts.range > 0 then
                    lines = vim.api.nvim_buf_get_lines(0, opts.line1 - 1, opts.line2, false)
                elseif vim.bo.filetype == "tex" then
                    lines = get_latex_math_block()
                    if not lines then
                        vim.notify("No LaTeX math environment found under cursor", vim.log.levels.WARN)
                        return
                    end
                else
                    local cursor = vim.api.nvim_win_get_cursor(0)[1]
                    lines = get_comment_block(cursor)
                end

                show_preview(lines)
            end, { range = true })

            vim.keymap.set("v", "<leader>mp", ":MathPreview<cr>", { silent = true })
            vim.keymap.set("n", "<leader>mp", "<cmd>MathPreview<cr>", { silent = true })
        end,
    },

    {
        "toppair/peek.nvim",
        build = "deno task --quiet build:fast",
        config = function()
            local peek = require("peek")
            local system_theme
            if vim.g.desktop_look then
                system_theme = vim.o.background -- follows the desktop look
            else
                system_theme = vim.fn.system('get_theme_mode'):gsub('\n', '')
            end
            if system_theme ~= "dark" then
                system_theme = "light"
            end

            peek.setup({
                auto_load = true,        -- whether to automatically load preview when
                -- entering another markdown buffer
                close_on_bdelete = true, -- close preview window on buffer delete

                syntax = true,           -- enable syntax highlighting, affects performance

                theme = system_theme,    -- 'dark' or 'light'

                update_on_change = true,

                app = { 'cromite', '--app=%s' }, -- 'webview', 'browser', string or a table of strings
                -- app = 'webview',
                -- explained below

                filetype = { 'markdown' }, -- list of filetypes to recognize as markdown

                -- relevant if update_on_change is true
                throttle_at = 200000,   -- start throttling when file exceeds this
                -- amount of bytes in size
                throttle_time = 'auto', -- minimum amount of time in milliseconds
                -- that has to pass before starting new render
            })

            vim.api.nvim_create_user_command("PeekOpen", peek.open, {})
            vim.api.nvim_create_user_command("PeekClose", peek.close, {})

            vim.keymap.set('n', '<leader>mD', ':PeekOpen<CR>', {
                silent = true,
                noremap = true,
                desc = 'Peek: Open Markdown preview'
            })


            local auto_preview = false
            -- function to toggle the auto-markdown-preview feature
            local function toggle_markdown_preview()
                if auto_preview then
                    -- disable auto-follow
                    auto_preview = false
                    if peek.is_open() then
                        peek.close()
                    end
                    vim.notify("Auto Markdown Preview: OFF", vim.log.levels.INFO)
                else
                    -- enable auto-follow
                    auto_preview = true
                    -- open if currently in markdown
                    if vim.bo.filetype == "markdown" and not peek.is_open() then
                        peek.open()
                    end
                    vim.notify("Auto Markdown Preview: ON", vim.log.levels.INFO)
                end
            end

            -- autocmd to handle buffer switching
            vim.api.nvim_create_augroup("PeekAutoPreview", { clear = true })

            vim.api.nvim_create_autocmd("BufEnter", {
                group = "PeekAutoPreview",
                callback = function()
                    if not auto_preview then
                        return
                    end
                    if vim.bo.filetype == "markdown" then
                        if not peek.is_open() then
                            peek.open()
                        end
                    else
                        if peek.is_open() then
                            peek.close()
                        end
                    end
                end,
            })

            -- map the toggle function
            vim.api.nvim_create_user_command("PeekToggleAuto", toggle_markdown_preview, {})
            vim.keymap.set("n", "<leader>md", toggle_markdown_preview, {
                silent = true,
                noremap = true,
                desc = "Peek: Toggle auto markdown preview (follow buffers)",
            })
        end,
    },

    {
        "3rd/image.nvim",
        config = function()
            require("image").setup({
                backend = "kitty",
                processor = "magick_cli", -- or  "magick_rock"
                integrations = {
                    markdown = {
                        enabled = true,
                        clear_in_insert_mode = false,
                        download_remote_images = true,
                        only_render_image_at_cursor = false,
                        floating_windows = false,        -- if true, images will be rendered in floating markdown windows
                        filetypes = { "markdown", "vimwiki" }, -- markdown extensions (ie. quarto) can go here
                    },
                    neorg = {
                        enabled = true,
                        filetypes = { "norg" },
                    },
                    typst = {
                        enabled = true,
                        filetypes = { "typst" },
                    },
                    html = {
                        enabled = false,
                    },
                    css = {
                        enabled = false,
                    },
                },
                max_width = nil,
                max_height = nil,
                max_width_window_percentage = nil,
                max_height_window_percentage = 50,
                window_overlap_clear_enabled = false,                                             -- toggles images when windows are overlapped
                window_overlap_clear_ft_ignore = { "cmp_menu", "cmp_docs", "" },
                editor_only_render_when_focused = false,                                          -- auto show/hide images when the editor gains/looses focus
                tmux_show_only_in_active_window = false,                                          -- auto show/hide images in the correct Tmux window (needs visual-activity off)
                hijack_file_patterns = { "*.png", "*.jpg", "*.jpeg", "*.gif", "*.webp", "*.avif" }, -- render image files as images when opened
            })
        end,
    },

    {
        "dustinblackman/oatmeal.nvim",
        config = function()
            require("oatmeal").setup({
                backend = "ollama",
                model = "gemma3-4b-terminal:latest",
                hotkey = "<leader>cp",
            })
        end,
    },
}
