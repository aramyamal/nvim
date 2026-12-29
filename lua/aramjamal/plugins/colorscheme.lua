-- Colorschemes. Moss Rose is the active one (set in lua/aramjamal/init.lua, which follows
-- the system light/dark theme); on a computer with desktop-look it is Material instead
-- (lua/aramjamal/desktop_look.lua). The others stay installed and load when selected.
return {
    {
        "marko-cerovac/material.nvim",
        lazy = not vim.g.desktop_look,
        priority = 1000,
        config = function()
            require("material").setup({
                styles = {
                    comments = { italic = true },
                    keywords = { italic = true },
                },
                plugins = {
                    "dap",
                    "gitsigns",
                    "mini",
                    "nvim-cmp",
                    "nvim-web-devicons",
                    "telescope",
                    "which-key",
                },
                -- cursor: Windows XP taskbar blue in the light XP style; in the dark
                -- Zephyr style ("darker") cursor and accent are a muted sage that
                -- matches kitty, tmux and the wallpaper
                custom_colors = function(colors)
                    if vim.g.material_style == "darker" then
                        colors.editor.cursor = "#8fae9c"
                        colors.editor.accent = "#8fae9c"
                    else
                        colors.editor.cursor = "#0053d2"
                    end
                end,
                -- the ~ after the end of a file in the comment colour (as before)
                custom_highlights = {
                    EndOfBuffer = { link = "Comment" },
                },
            })
        end,
    },

    {
        "nlebedevinc/moss-rose.nvim",
        lazy = vim.g.desktop_look,
        priority = 1000,
        config = function()
            -- Changes are made in Moss Rose's palette, not group by group, so every
            -- group sharing a colour changes together.
            --
            -- `line` (hairline borders): FloatBorder (which-key, Lazy, LSP hovers),
            -- TelescopeBorder and WinSeparator. Moss Rose's own #262626 / #e2e2e2 were
            -- nearly invisible; these are tmux-bar greys with more contrast.
            local palette_changes = {
                dark = { line = "#8a8a8a" },
                light = { line = "#6b6b6b" },
            }
            -- Moss Rose reloads its palette files on every :colorscheme, so the changes
            -- go into the palette function it builds all groups from
            local moss_rose = require("moss-rose")
            local base_palette = moss_rose.palette
            moss_rose.palette = function(variant)
                local palette = vim.deepcopy(base_palette(variant))
                for name, color in pairs(palette_changes[palette.variant] or {}) do
                    palette[name] = color
                end
                return palette
            end

            moss_rose.setup({
                variant = "auto",    -- follows 'background': dark or light
                transparent = true,  -- no background, the terminal shows through
                -- groups that should use a different palette colour than Moss Rose gives them
                overrides = function(p)
                    return {
                        -- the ~ after the end of a file: Moss Rose hides them (p.base);
                        -- show them in the comment colour
                        EndOfBuffer = { fg = p.muted },
                        -- the 81/101 column guides (virt-column.nvim, ui.lua) are thin
                        -- lines in the indent-guide colour, like MiniIndentscopeSymbol
                        VirtColumn = { fg = p.faint },
                        ColorColumn = {},
                    }
                end,
            })
        end,
    },

    {
        "olimorris/onedarkpro.nvim",
        lazy = true,
        config = function()
            require("onedarkpro").setup({
                options = { transparency = true }, -- no background, as with mellifluous
                styles = { -- onedarkpro has no italics by default
                    comments = "italic",
                    keywords = "italic",
                    conditionals = "italic",
                },
            })
        end,
    },

    {
        "ramojus/mellifluous.nvim",
        lazy = true,
        config = function()
            require("mellifluous").setup({
                transparent_background = {
                    enabled = true,
                },
            })
        end,
    },

    {
        "neanias/everforest-nvim",
        lazy = true,
        config = function()
            require("everforest").setup({
                background = "medium",
                italics = true,
            })
        end,
    },

    {
        "zenbones-theme/zenbones.nvim",
        lazy = true,
        dependencies = "rktjmp/lush.nvim",
    },

    {
        -- also used by colors/base16-blackgaze.lua
        "RRethy/base16-nvim",
        lazy = true,
        init = function()
            vim.g.base16_color_modifiers = {
                Comment = "fg=green",
            }
        end,
    },
}
