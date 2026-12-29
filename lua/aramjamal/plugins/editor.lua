return {
    { "nvim-lua/plenary.nvim", lazy = true },

    {
        "nvim-telescope/telescope.nvim",
        dependencies = { "nvim-lua/plenary.nvim" },
        config = function()
            local telescope = require("telescope")
            local builtin = require("telescope.builtin")
            local actions = require("telescope.actions")
            local action_state = require("telescope.actions.state")

            telescope.setup({
                defaults = {
                    mappings = {
                        i = {
                            ["<C-k>"] = actions.move_selection_previous,
                            ["<C-j>"] = actions.move_selection_next,
                        },
                    },
                },
            })

            vim.keymap.set("n", "<leader>ff", builtin.find_files, { desc = "Telescope: Find Files" })
            vim.keymap.set("n", "<leader>fh", builtin.git_files, { desc = "Telescope: Find Git Files" })
            vim.keymap.set("n", "<leader>fg", builtin.live_grep, { desc = "Telescope: Live Grep" })
            vim.keymap.set("n", "<leader>fc", function()
                builtin.find_files({ cwd = "~/.config/nvim" })
            end, { desc = "Telescope: Find Config Files" })

            -- Map ? to Telescope keymaps
            vim.keymap.set("n", "?", builtin.keymaps, { desc = "Telescope Keymaps" })

            -- Diff current file against another picked from Telescope
            local function diff_with_current_file()
                builtin.find_files({
                    prompt_title = "Select file to diff against your current one",
                    attach_mappings = function(_, map)
                        local function open_diff(prompt_bufnr)
                            local selection = action_state.get_selected_entry()
                            actions.close(prompt_bufnr)

                            if not selection then
                                print("No file selected")
                                return
                            end

                            local current_file = vim.fn.expand("%:p")
                            local target_file = selection.path or selection.filename

                            if current_file == "" then
                                print("No current file to diff against")
                                return
                            end

                            -- Open a new tab with diff between the two files
                            vim.cmd("tabnew " .. target_file)          -- open the chosen file in a new tab
                            vim.cmd("vert diffsplit " .. current_file) -- vertical diff split with current file
                        end

                        map("i", "<CR>", open_diff)
                        map("n", "<CR>", open_diff)
                        return true
                    end,
                })
            end

            vim.keymap.set("n", "<leader>df", diff_with_current_file,
                { desc = "Diff current file against another file (native diffsplit)" })
        end,
    },

    {
        "theprimeagen/harpoon",
        config = function()
            local mark = require("harpoon.mark")
            local ui = require("harpoon.ui")

            vim.keymap.set("n", "<leader>a", mark.add_file, { desc = "Harpoon: Add File" })
            vim.keymap.set("n", "<C-e>", ui.toggle_quick_menu, { desc = "Harpoon: Toggle Quick Menu" })

            for n = 1, 9 do
                vim.keymap.set("n", "<leader>" .. n, function() ui.nav_file(n) end,
                    { desc = "Harpoon: Go to File " .. n })
            end
            vim.keymap.set("n", "<leader>0", function() ui.nav_file(10) end, { desc = "Harpoon: Go to File 10" })
        end,
    },

    {
        "mbbill/undotree",
        config = function()
            vim.keymap.set("n", "<leader>u", vim.cmd.UndotreeToggle, { desc = "Undotree: Toggle Undo Tree" })
        end,
    },

    {
        "numToStr/Comment.nvim",
        config = function()
            require("Comment").setup({
                toggler = {
                    line = "<C-\\>",
                },
                opleader = {
                    line = "<C-\\>",
                },
            })

            vim.keymap.set("x", "/", "<Plug>(comment_toggle_linewise_visual)")
        end,
    },

    {
        "windwp/nvim-autopairs",
        event = "InsertEnter",
        config = function()
            require("nvim-autopairs").setup({
                -- default minus "%$": still pair brackets right before a closing $ in math
                ignored_next_char = [=[[%w%%%'%[%"%.%`]]=],
            })
        end,
    },

    {
        "stevearc/oil.nvim",
        config = function()
            vim.keymap.set("n", "-", "<CMD>Oil<CR>", { desc = "Open parent directory" })

            require("oil").setup({
                default_file_explorer = false,
                columns = {
                    "icon",
                    "size",
                    "mtime",
                },
                buf_options = {
                    buflisted = false,
                    bufhidden = "hide",
                },
                win_options = {
                    wrap = false,
                    signcolumn = "no",
                    cursorcolumn = false,
                    foldcolumn = "0",
                    spell = false,
                    list = false,
                    conceallevel = 3,
                    concealcursor = "nvic",
                },
                delete_to_trash = false,
                skip_confirm_for_simple_edits = false,
                prompt_save_on_select_new_entry = true,
                cleanup_delay_ms = 2000,
                lsp_file_methods = {
                    enabled = true,
                    timeout_ms = 1000,
                    autosave_changes = false,
                },
                constrain_cursor = "editable",
                watch_for_changes = false,
                keymaps = {
                    ["g?"] = { "actions.show_help", mode = "n" },
                    ["<CR>"] = "actions.select",
                    ["<leader>v"] = { "actions.select", opts = { vertical = true } },
                    ["<leader>h"] = { "actions.select", opts = { horizontal = true } },
                    ["<leader>t"] = { "actions.select", opts = { tab = true } },
                    ["<C-p>"] = "actions.preview",
                    ["<leader>p"] = "actions.preview",
                    ["<C-c>"] = { "actions.close", mode = "n" },
                    ["<leader>c"] = { "actions.close", mode = "n" },
                    ["<leader>r"] = "actions.refresh",
                    ["-"] = { "actions.parent", mode = "n" },
                    ["_"] = { "actions.open_cwd", mode = "n" },
                    ["`"] = { "actions.cd", mode = "n" },
                    ["~"] = { "actions.cd", opts = { scope = "tab" }, mode = "n" },
                    ["gs"] = { "actions.change_sort", mode = "n" },
                    ["gx"] = "actions.open_external",
                    ["g."] = { "actions.toggle_hidden", mode = "n" },
                    ["g\\"] = { "actions.toggle_trash", mode = "n" },
                },
                use_default_keymaps = false,
                view_options = {
                    show_hidden = true,
                    is_hidden_file = function(name, bufnr)
                        return name:match("^%.") ~= nil
                    end,
                    is_always_hidden = function(name, bufnr)
                        return false
                    end,
                    natural_order = "fast",
                    case_insensitive = false,
                    sort = {
                        { "type", "asc" },
                        { "name", "asc" },
                    },
                    highlight_filename = function(entry, is_hidden, is_link_target, is_link_orphan)
                        return nil
                    end,
                },
                extra_scp_args = {},
                git = {
                    add = function(path) return false end,
                    mv = function(src_path, dest_path) return false end,
                    rm = function(path) return false end,
                },
                float = {
                    padding = 2,
                    max_width = 0,
                    max_height = 0,
                    border = "rounded",
                    win_options = {
                        winblend = 0,
                    },
                    get_win_title = nil,
                    preview_split = "auto",
                    override = function(conf)
                        return conf
                    end,
                },
                preview_win = {
                    update_on_cursor_moved = true,
                    preview_method = "fast_scratch",
                    disable_preview = function(filename)
                        return false
                    end,
                    win_options = {},
                },
                confirmation = {
                    max_width = 0.9,
                    min_width = { 40, 0.4 },
                    width = nil,
                    max_height = 0.9,
                    min_height = { 5, 0.1 },
                    height = nil,
                    border = "rounded",
                    win_options = {
                        winblend = 0,
                    },
                },
                progress = {
                    max_width = 0.9,
                    min_width = { 40, 0.4 },
                    width = nil,
                    max_height = { 10, 0.9 },
                    min_height = { 5, 0.1 },
                    height = nil,
                    border = "rounded",
                    minimized_border = "none",
                    win_options = {
                        winblend = 0,
                    },
                },
                ssh = {
                    border = "rounded",
                },
                keymaps_help = {
                    border = "rounded",
                },
            })
        end,
    },

    {
        "folke/flash.nvim",
        config = function()
            require("flash").setup({})

            vim.keymap.set({ "n", "x", "o" }, "s", function() require("flash").jump() end, { desc = "Flash" })
            vim.keymap.set({ "n", "x", "o" }, "S", function() require("flash").treesitter() end,
                { desc = "Flash Treesitter" })
            vim.keymap.set("o", "r", function() require("flash").remote() end, { desc = "Remote Flash" })
            vim.keymap.set({ "o", "x" }, "R", function() require("flash").treesitter_search() end,
                { desc = "Treesitter Search" })
            vim.keymap.set("c", "<c-s>", function() require("flash").toggle() end, { desc = "Toggle Flash Search" })
        end,
    },

    {
        "johnfrankmorgan/whitespace.nvim",
        config = function()
            require("whitespace-nvim").setup({
                highlight = "DiffDelete",
                ignored_filetypes = { "TelescopePrompt", "Trouble", "help", "dashboard" },
                ignore_terminal = true,
                return_cursor = true,
            })

            -- remove trailing whitespace with a keybinding
            vim.keymap.set("n", "<Leader>tw", require("whitespace-nvim").trim, { desc = "Trim trailing whitespace" })
        end,
    },

    {
        "folke/todo-comments.nvim",
        dependencies = { "nvim-lua/plenary.nvim" },
        config = function()
            require("todo-comments").setup({
                signs = false,
            })
        end,
    },

    {
        "andymass/vim-matchup",
        init = function()
            vim.g.matchup_matchparen_offscreen = { method = "popup" }
        end,
    },

    {
        "folke/persistence.nvim",
        config = function()
            require("persistence").setup()

            vim.keymap.set("n", "<leader>ps", function() require("persistence").load() end,
                { desc = "Persistence: Load all previous sessions" })

            -- Restore the session on startup (after 200 ms, so other plugins can start),
            -- only if launched by tmux-resurrect
            if os.getenv("NVIM_TMUX_RESTORED") then
                vim.defer_fn(function()
                    pcall(require("persistence").load)
                end, 200)
            end
        end,
    },

    {
        "aserowy/tmux.nvim",
        config = function()
            require("tmux").setup()
        end,
    },

    {
        "akinsho/toggleterm.nvim",
        config = function()
            require("toggleterm").setup({
                shade_terminals = false,
            })

            local opts = { noremap = true, silent = true }
            local function o(desc) return vim.tbl_extend("force", opts, { desc = desc }) end

            vim.keymap.set("n", "<leader>tm", "<cmd>ToggleTerm<cr>", o("ToggleTerm: Toggle terminal"))
            vim.keymap.set("n", "<leader>ta", "<cmd>ToggleTermToggleAll<cr>", o("ToggleTerm: Toggle all terminals"))
            vim.keymap.set("n", "<leader>tn", "<cmd>TermNew<cr>", o("ToggleTerm: Create new terminal"))
            vim.keymap.set("n", "<leader>ts", "<cmd>TermSelect<cr>", o("ToggleTerm: Select terminal"))
            vim.keymap.set("n", "<leader>tr", "<cmd>ToggleTermSetName<cr>", o("ToggleTerm: Rename terminal"))

            vim.keymap.set("t", "<C-k>", "<Cmd>wincmd k<CR>", opts)
            vim.keymap.set("t", "<C-h>", "<Cmd>wincmd h<CR>", opts)
        end,
    },

    {
        "folke/snacks.nvim",
        priority = 1000,
        config = function()
            require("snacks").setup({
                terminal = {},
                -- start screen (nvim without a file), laid out like LazyVim's
                dashboard = {
                    preset = {
                        header = [[
⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⣀⡀⢀⠀⠀⢀⣀⣤⠤⡀⢀⣼⠓⣦⢤⣄⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀
⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⢠⠃⠩⣽⠇⠀⠸⣌⠙⢦⢻⢸⠁⡠⠎⣠⠾⠁⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀
⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⢻⠀⣼⣽⡄⠀⠀⠈⠱⣜⡟⣾⡾⢕⣋⣁⡀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀
⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠈⣦⣿⡽⠃⠀⠀⠀⠀⣻⣟⣱⣖⣉⠀⢠⡟⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀
⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⢿⣿⠇⠀⠀⠀⢀⡾⠗⠋⠛⢆⡈⠱⣽⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⡄⣆⠆⢧⡢⠢⡂⢄⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀
⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⢀⣙⣆⠀⠀⡰⠋⠀⠀⠀⠀⠀⠛⠛⠋⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⢀⢄⠨⠝⢔⠽⠿⡪⢢⠤⣁⠣⡀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀
⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⣴⠖⢒⣯⡜⠹⣆⣰⠅⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠈⠉⠱⣅⢇⢆⠊⠆⠃⠓⡥⢑⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀
⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠹⣞⣷⠃⠀⠀⠈⣿⠀⠀⠀⠀⢀⣠⢤⠴⠞⡇⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠈⢧⢣⢣⢡⣐⡽⢃⡁⢢⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀
⠀⠀⠀⠀⠀⠀⠀⠀⠀⢀⣀⣀⣈⣽⣤⣄⣀⠀⠙⣆⠀⠀⠀⢿⠈⠙⣄⡼⠃⠀⢀⠖⠏⠙⡆⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⣗⣵⣵⣏⠓⠌⢑⠌⡂⣐⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀
⠀⠀⠀⠀⠀⠀⢀⣴⠺⠩⠔⣻⢋⣾⡿⡟⠉⠙⣾⢻⡀⠀⠀⠀⠑⢤⡟⠁⠀⡰⢋⡠⠔⠊⠉⠲⣄⠀⠀⠀⠀⠀⠀⠀⠀⢰⣿⢽⢧⢘⠌⢦⠑⢕⠠⡒⢨⢠⢀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀
⠀⠀⠀⠀⠀⠀⠘⠛⠚⣦⢀⡇⡾⠽⠀⢳⡀⠀⠙⣷⡇⠀⠀⠀⠀⢠⠃⢀⡴⠿⠓⠒⠲⠤⠤⠾⠋⠀⠀⠀⠀⠀⠀⠀⠀⣲⡹⣽⢎⢷⣹⢸⠌⢢⠣⡪⡢⢣⠱⠱⣑⠤⡀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀
⠀⠀⠀⠀⠀⠀⠀⠀⠀⠉⠉⠐⠿⠼⠏⠛⠁⠀⠀⢹⣷⡲⡦⣄⣀⣿⣔⣉⣀⣀⣀⣀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠠⣓⢿⢹⣮⢗⢳⡢⡫⣢⡑⡢⢈⢪⠪⣢⢆⠣⢣⠳⢔⡀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀
⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⢰⡇⢳⣽⢧⡿⠋⢀⡉⢯⠲⣄⠈⠉⠒⢄⠀⠀⠀⠀⠀⠀⠀⠀⠀⢘⣞⣟⡿⣧⢻⡹⡐⡝⢔⢑⠌⢜⢜⢜⠢⢕⢝⣌⣍⠜⠮⢜⢄⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀
⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠘⡇⣴⣿⠿⠀⠀⡟⢷⡀⣆⠘⠃⣠⢶⠿⠀⠀⠀⠀⠀⠀⠀⠀⠀⢸⡪⡾⡽⣝⣗⢽⢜⢜⢜⢜⢌⡜⢖⡙⢝⡢⠕⢕⢜⢧⢎⠢⣱⣱⢠⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀
⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⣧⡿⠏⠀⠀⢸⡇⠈⡇⠉⠛⠛⠉⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠐⢝⢮⣫⢷⢽⢽⡕⡗⡕⢜⡌⣿⡘⢽⣄⠻⣕⡅⣇⣇⢻⡊⡦⡑⢵⠥⡀⠀⠀⠀⠀⠀⠀⠀⠀⠀
⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠸⡿⠃⠀⡸⣆⠸⠇⢰⠇⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⢩⢳⡳⣫⢿⣽⡺⡕⣿⢸⡷⡘⣷⡘⢳⣕⡈⡧⡈⢪⣳⡪⡮⡇⠇⢎⡲⡀⠀⠀⠀⠀⠀⠀⠀⠀
⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⢀⣀⣀⣀⠀⠀⢸⠃⠀⣰⠃⢸⣸⢆⡏⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠩⢿⡺⣝⡮⡯⣗⢿⣇⢿⡎⢵⣯⠄⢻⡶⡈⢷⡈⢑⠫⢎⣓⣝⢷⡕⣮⡂⠀⠀⠀⠀⠀⠀⠀
⠀⠀⠀⠀⠀⡴⠒⠋⠉⣉⣭⣿⣟⠃⠀⠀⠀⠉⣲⡞⠀⠀⢿⠀⢸⠇⡜⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠘⢯⡺⣽⡪⣓⣿⡗⣼⣿⢢⢿⣯⢈⣿⣕⠸⣖⡁⢹⠱⢮⣐⣠⡉⠰⡝⡄⠀⠀⠀⠀⠀⠀
⠀⠀⠀⠀⣜⠁⣀⣴⢾⠋⣸⡏⢧⠀⠀⠀⠀⠀⠀⡇⠀⠀⢿⠖⢾⠞⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠸⢱⢹⡢⡝⡜⡾⡏⣎⢾⡿⣲⡹⢣⡆⢻⡇⡚⢹⡴⡱⠡⢑⢭⣣⢣⠢⡀⠀⠀⠀⠀
⠀⠀⠀⠀⣨⠟⢱⠃⣷⠀⡇⠳⡀⠑⠦⣀⠀⠀⢰⠇⠀⠀⠈⣦⠋⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠑⠱⣳⡱⡕⣝⢼⢳⢱⢹⢏⢾⣿⠨⣹⠇⡜⡐⢅⠪⣔⠨⣳⢯⡺⣱⢄⠀⠀⠀
⠀⠀⠀⣼⠁⠀⠁⠀⠘⡆⠙⠦⣀⣗⠚⠉⠀⠀⡝⠀⠀⠀⣰⠃⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠉⠚⠮⡮⣧⡳⣝⢼⢜⣏⢎⠏⠊⠀⠈⠀⠀⠀⠉⠊⢷⣝⣞⣕⡕⡄⠀
⠀⠀⠀⢻⣀⣤⡀⠀⢀⡟⠀⠀⠀⠀⠀⠀⠀⢰⠃⠀⣠⠞⠁⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⢀⣴⡗⠉⠀⢀⢎⠇⠁⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠈⠛⠿⣿⡮⠀
⠀⠀⠀⠀⠀⠀⠋⠒⠋⠀⠀⠀⠀⣀⠀⠀⢠⠇⡤⠚⠁⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⢀⣀⡀⡠⣤⣤⣴⢿⣿⣄⣀⢠⢊⠄⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀
⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠙⡟⢦⣿⠊⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠁⠉⠉⠉⠉⡩⡹⠍⢤⢈⡯⡪⠪⠖⠖⠎⠒⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀
⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠓⡼⠁⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠈⠁⠉⠀⠀⠁⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀
⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⣰⠃⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀
⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⢠⠇⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀
⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⢠⠏⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀
⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠏⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀]],
                        keys = {
                            { icon = " ", key = "f", desc = "Find File", action = ":Telescope find_files" },
                            { icon = " ", key = "n", desc = "New File", action = ":ene | startinsert" },
                            { icon = " ", key = "g", desc = "Find Text", action = ":Telescope live_grep" },
                            { icon = " ", key = "r", desc = "Recent Files", action = ":Telescope oldfiles" },
                            { icon = " ", key = "c", desc = "Config", action = ":Telescope find_files cwd=~/.config/nvim" },
                            { icon = " ", key = "s", desc = "Restore Session", action = function() require("persistence").load() end },
                            { icon = "󰒲 ", key = "l", desc = "Lazy", action = ":Lazy" },
                            { icon = " ", key = "q", desc = "Quit", action = ":qa" },
                        },
                    },
                    sections = {
                        { section = "header" },
                        { section = "keys", gap = 1, padding = 1 },
                        { section = "startup" },
                    },
                },
            })
        end,
    },

    {
        "sontungexpt/stcursorword",
        config = function()
            require("stcursorword").setup()
        end,
    },

    {
        "brenoprata10/nvim-highlight-colors",
        config = function()
            require("nvim-highlight-colors").setup({})
        end,
    },

    {
        "Isrothy/neominimap.nvim",
        version = "v3.*",
        init = function()
            vim.g.neominimap = {
                auto_enable = false,
            }
        end,
        config = function()
            vim.keymap.set("n", "<leader>mm", "<cmd>Neominimap WinToggle<cr>", { desc = "Toggle minimap (window)" })
        end,
    },

    -- which-key, set up as in LazyVim: the "helix" popup and named groups,
    -- here for this config's own <leader> keys
    {
        "folke/which-key.nvim",
        event = "VeryLazy",
        opts = {
            preset = "helix",
            win = { border = "rounded" }, -- a visible edge around the popup
            spec = {
                -- Harpoon: one entry for <leader>1 .. <leader>0 instead of ten
                { "<leader>1", desc = "Harpoon: go to file 1-9 (0 = 10)" },
                { "<leader>2", hidden = true },
                { "<leader>3", hidden = true },
                { "<leader>4", hidden = true },
                { "<leader>5", hidden = true },
                { "<leader>6", hidden = true },
                { "<leader>7", hidden = true },
                { "<leader>8", hidden = true },
                { "<leader>9", hidden = true },
                { "<leader>0", hidden = true },
                -- remaps without a description
                { "<leader>y", desc = "Yank to clipboard", mode = { "n", "x" } },
                { "<leader>Y", desc = "Yank line to clipboard" },
                {
                    mode = { "n", "x" },
                    { "<leader>c", group = "code" },
                    { "<leader>d", group = "diff/debug/diagnostics" },
                    { "<leader>f", group = "find" },
                    { "<leader>g", group = "git" },
                    { "<leader>m", group = "markdown/math/minimap", icon = { icon = "󰍔 ", color = "blue" } },
                    { "<leader>p", group = "project/session" },
                    { "<leader>t", group = "terminal" },
                    { "[", group = "prev" },
                    { "]", group = "next" },
                    { "g", group = "goto" },
                    { "z", group = "fold" },
                    { "<leader>w", group = "windows", proxy = "<c-w>" },
                    { "gx", desc = "Open with system app" },
                },
            },
        },
        keys = {
            {
                "<leader>?",
                function() require("which-key").show({ global = false }) end,
                desc = "Buffer Keymaps (which-key)",
            },
            {
                "<c-w><space>",
                function() require("which-key").show({ keys = "<c-w>", loop = true }) end,
                desc = "Window Hydra Mode (which-key)",
            },
        },
    },
}
