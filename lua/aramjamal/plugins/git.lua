return {
    {
        "tpope/vim-fugitive",
        config = function()
            vim.keymap.set("n", "<leader>gs", vim.cmd.Git, { desc = "Fugitive: Git Status" })
        end,
    },

    {
        "lewis6991/gitsigns.nvim",
        config = function()
            require("gitsigns").setup({
                current_line_blame = true,
            })

            vim.keymap.set("n", "<leader>gi", function()
                vim.cmd("Gitsigns toggle_current_line_blame")
            end, { desc = "Git Blame Inline Toggle" })

            vim.keymap.set("n", "<leader>gl", "<Cmd>Gitsigns blame_line<CR>", { desc = "Git Blame Line" })

            vim.keymap.set("n", "<leader>gB", "<Cmd>Gitsigns blame<CR>", { desc = "Git Blame (gitsigns.nvim)" })
        end,
    },

    {
        "FabijanZulj/blame.nvim",
        dependencies = { "sindrets/diffview.nvim" },
        config = function()
            require("blame").setup({
                commit_detail_view = function(commit_hash, row, file_path)
                    -- Normalize file path (relative to repo root)
                    local rel_path = vim.fn.fnamemodify(file_path, ":.")

                    -- Open Diffview for just that commit and file
                    vim.cmd("DiffviewOpen " .. commit_hash .. "^! -- " .. rel_path)

                    -- Close sidebar
                    local view = require("diffview.lib").get_current_view()
                    if view and view.panel then
                        view.panel:close()
                    end
                end,
            })

            vim.keymap.set("n", "<leader>gb", vim.cmd.BlameToggle, { desc = "Git Blame (blame.nvim)" })
        end,
    },

    {
        "sindrets/diffview.nvim",
        config = function()
            -- Diffview toggle: close it if open, else open it
            local function toggle_diffview()
                if require("diffview.lib").get_current_view() then
                    vim.cmd("DiffviewClose")
                else
                    vim.cmd("DiffviewOpen")
                end
            end

            vim.keymap.set("n", "<leader>dv", toggle_diffview, { desc = "Diffview: Toggle diff view open/close" })
            -- <leader>df (diff the current file against another) is in editor.lua with Telescope.
        end,
    },
}
