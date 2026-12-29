return {
    "echasnovski/mini.icons",
    "nvim-tree/nvim-web-devicons",

    -- draw 'colorcolumn' (81, 101 in set.lua) as thin lines instead of solid bars
    {
        "lukas-reineke/virt-column.nvim",
        config = function()
            require("virt-column").setup({
                char = "│",
                highlight = "VirtColumn",
                exclude = { filetypes = { "snacks_dashboard", "lazy", "mason", "help", "oil" } },
            })
        end,
    },

    {
        "nvim-mini/mini.indentscope",
        config = function()
            require("mini.indentscope").setup({})

            -- no indent guide on the start screen and in other UI buffers
            -- (the start screen sets its filetype without firing FileType, so also
            -- check on BufEnter and on snacks' own "dashboard opened" event)
            local no_guide = {
                snacks_dashboard = true, lazy = true, mason = true, help = true,
                oil = true, toggleterm = true, undotree = true,
            }
            local function check(buf)
                if no_guide[vim.bo[buf].filetype] then
                    vim.b[buf].miniindentscope_disable = true
                    pcall(MiniIndentscope.undraw)
                end
            end
            vim.api.nvim_create_autocmd({ "FileType", "BufEnter" }, {
                callback = function(args) check(args.buf) end,
            })
            vim.api.nvim_create_autocmd("User", {
                pattern = "SnacksDashboardOpened",
                callback = function() vim.schedule(function() check(vim.api.nvim_get_current_buf()) end) end,
            })
        end,
    },

    {
        "nvim-lualine/lualine.nvim",
        dependencies = { "nvim-tree/nvim-web-devicons" },
        config = function()
            -- Status line in the colours of the tmux theme (~/.config/tmux/zenwritten_*.conf),
            -- so the two bars at the bottom match: grey bar, darker grey block for the mode.
            -- Insert, visual and replace keep a colour so the mode stays visible.
            local function tmux_theme()
                local c
                if vim.o.background == "dark" then
                    c = { bar = "#2a2a2a", fg = "#9a9a9a", block = "#525252", blockfg = "#bbbbbb",
                        insert = "#5da07a", visual = "#6099c0", replace = "#de6e7c", on = "#000000" }
                else
                    c = { bar = "#d8d8d8", fg = "#8b8b8b", block = "#b4b4b4", blockfg = "#5d5d5d",
                        insert = "#1e754f", visual = "#3b8992", replace = "#a8334c", on = "#ffffff" }
                end
                local function mode(bg, fg)
                    return {
                        a = { bg = bg, fg = fg, gui = "bold" },
                        b = { bg = c.bar, fg = c.blockfg },
                        c = { bg = c.bar, fg = c.fg },
                    }
                end
                return {
                    normal = mode(c.block, c.blockfg),
                    insert = mode(c.insert, c.on),
                    visual = mode(c.visual, c.on),
                    replace = mode(c.replace, c.on),
                    command = mode(c.block, c.blockfg),
                    inactive = {
                        a = { bg = c.bar, fg = c.fg },
                        b = { bg = c.bar, fg = c.fg },
                        c = { bg = c.bar, fg = c.fg },
                    },
                }
            end

            local opts = {
                options = {
                    icons_enabled = true,
                    theme = "auto", -- replaced by tmux_theme() below
                    component_separators = { left = "", right = "" },
                    section_separators = { left = "", right = "" },
                    disabled_filetypes = {
                        statusline = {},
                        winbar = {},
                    },
                    ignore_focus = {},
                    always_divide_middle = true,
                    always_show_tabline = true,
                    globalstatus = false,
                    refresh = {
                        statusline = 100,
                        tabline = 100,
                        winbar = 100,
                    },
                },
                sections = {
                    lualine_a = { "mode" },
                    lualine_b = { "branch", "diff", "diagnostics" },
                    lualine_c = { "filename" },
                    lualine_x = { "encoding", "fileformat", "filetype" },
                    lualine_y = { "progress" },
                    lualine_z = { "location" },
                },
                inactive_sections = {
                    lualine_a = {},
                    lualine_b = {},
                    lualine_c = { "filename" },
                    lualine_x = { "location" },
                    lualine_y = {},
                    lualine_z = {},
                },
                tabline = {},
                winbar = {},
                inactive_winbar = {},
                extensions = {},
            }

            local function setup()
                opts.options.theme = tmux_theme()
                require("lualine").setup(opts)
            end
            setup()
            -- follow light/dark switches (the theme scripts change the colorscheme)
            vim.api.nvim_create_autocmd("ColorScheme", { callback = setup })
        end,
    },
}
