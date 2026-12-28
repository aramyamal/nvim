local function bootstrap_pckr()
    local pckr_path = vim.fn.stdpath("data") .. "/pckr/pckr.nvim"

    if not (vim.uv or vim.loop).fs_stat(pckr_path) then
        vim.fn.system({
            'git',
            'clone',
            "--filter=blob:none",
            'https://github.com/lewis6991/pckr.nvim',
            pckr_path
        })
    end

    vim.opt.rtp:prepend(pckr_path)
end

bootstrap_pckr()

local cmd = require('pckr.loader.cmd')
require('pckr').add {

    {
        'nvim-telescope/telescope.nvim',
        requires = { { 'nvim-lua/plenary.nvim' } }
    },

    {
        "neanias/everforest-nvim",
        config = function()
            require("everforest").setup({
                background = "medium",
                italics = true,
            })
        end,
    },

    {
        'nvim-treesitter/nvim-treesitter',
        -- run = function()
        --     local ts_update = require('nvim-treesitter.install').update({ with_sync = true })
        --     ts_update()
        -- end,

    },

    {
        'theprimeagen/harpoon'
    },

    {
        'mbbill/undotree'
    },

    {
        'tpope/vim-fugitive'
    },

    {
        'numToStr/Comment.nvim',
        config = function()
            require('Comment').setup()
        end
    },

    {
        "windwp/nvim-autopairs",
        event = "InsertEnter",
        config = function()
            require("nvim-autopairs").setup {
                -- default minus "%$": still pair brackets right before a closing $ in math
                ignored_next_char = [=[[%w%%%'%[%"%.%`]]=],
            }
        end
    },
    -- LSP Zero
    {
        'VonHeikemen/lsp-zero.nvim',
        branch = 'v3.x',
        requires = {
            { 'williamboman/mason.nvim' },
            { 'williamboman/mason-lspconfig.nvim' },

            { 'neovim/nvim-lspconfig' },
            { 'hrsh7th/nvim-cmp' },
            { 'hrsh7th/cmp-nvim-lsp' },
            { 'L3MON4D3/LuaSnip' },
        }
    },
    "tamago324/nlsp-settings.nvim", -- language server settings defined in json for

    -- DAP
    "williamboman/mason.nvim",
    "mfussenegger/nvim-dap",
    "jay-babu/mason-nvim-dap.nvim",
    "rcarriga/nvim-dap-ui",
    "nvim-neotest/nvim-nio",

    "nvim-lua/plenary.nvim",

    { 'nfrid/treesitter-utils' },

    --  'mfussenegger/nvim-jdtls';

    {
        "stevearc/oil.nvim",
    },

    'echasnovski/mini.icons',
    'nvim-tree/nvim-web-devicons',

    "3rd/image.nvim",

    {
        'nvim-lualine/lualine.nvim',
        requires = { 'nvim-tree/nvim-web-devicons', opt = true }
    },

    "RRethy/base16-nvim",

    "lewis6991/gitsigns.nvim",

    "FabijanZulj/blame.nvim",

    "aserowy/tmux.nvim",

    {
        "dustinblackman/oatmeal.nvim",
    },

    'brenoprata10/nvim-highlight-colors',

    {
        "folke/persistence.nvim",
        event = "BufReadPre" -- this will only start session saving when an actual file was opened
    },

    "stevearc/conform.nvim",

    "sebostien/spin.nvim",

    {
        "toppair/peek.nvim",
        run = "deno task --quiet build:fast"
    },

    "sontungexpt/stcursorword",

    {
        "L3MON4D3/LuaSnip",
        -- follow latest release.
        tag = "v2.*", -- Replace <CurrentMajor> by the latest released major (first number of latest release)
        -- install jsregexp (optional!:).
        run = "make install_jsregexp",
        requires = "rafamadriz/friendly-snippets"
    },

    "rafamadriz/friendly-snippets",

    'saadparwaiz1/cmp_luasnip',

    {
        "rachartier/tiny-code-action.nvim",
        requires = {
            "nvim-lua/plenary.nvim",
            -- optional picker via telescope
            "nvim-telescope/telescope.nvim",
            -- optional picker via fzf-lua
            "ibhagwan/fzf-lua",
        },
        event = "LspAttach",
        config = function()
            require("tiny-code-action")
        end,
    },

    "akinsho/toggleterm.nvim",

    "sindrets/diffview.nvim",

    { "barreiroleo/ltex-extra.nvim" },

    "folke/snacks.nvim",

    "nvim-mini/mini.indentscope",

    "mlr-msft/vim-loves-dafny",

    {
        "zenbones-theme/zenbones.nvim",
        requires = "rktjmp/lush.nvim",
    },

    {
        "nlebedevinc/moss-rose.nvim",
        config = function()
            require("moss-rose").setup({
                variant = "auto",    -- follows 'background': dark or light
                transparent = true,  -- no background, the terminal shows through
            })
        end,
    },

    {
        "olimorris/onedarkpro.nvim",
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
        config = function()
            require("mellifluous").setup({
                transparent_background = {
                    enabled = true,
                },
            })
        end,
    },

    -- {
    --     'MeanderingProgrammer/render-markdown.nvim',
    --     after = { 'nvim-treesitter' },
    -- },

    {
        "folke/todo-comments.nvim",
        requires = "nvim-lua/plenary.nvim",
        config = function()
            require("todo-comments").setup({})
        end,
    },

    {
        "Julian/lean.nvim",
        event = { 'BufReadPre *.lean', 'BufNewFile *.lean' },

        requires = {
            -- optional dependencies:

            -- a completion engine
            --    hrsh7th/nvim-cmp or Saghen/blink.cmp are popular choices

            'nvim-telescope/telescope.nvim', -- for Lean-specific pickers
            'andymass/vim-matchup',          -- for enhanced % motion behavior
            'andrewradev/switch.vim',        -- for switch support
            'tomtom/tcomment_vim',           -- for commenting
        },

    },

    {
        'andymass/vim-matchup',
        setup = function()
            -- may set any options here
            vim.g.matchup_matchparen_offscreen = { method = "popup" }
        end
    },

    {
        "Isrothy/neominimap.nvim",
        version = "v3.x.x",
        config = function()
            -- basic config
            vim.g.neominimap = {
                auto_enable = false,
            }

            -- your ONLY keymap
            vim.keymap.set("n", "<leader>mm", "<cmd>Neominimap WinToggle<cr>", {
                desc = "Toggle minimap (window)"
            })
        end,
    },
    {
        "lervag/vimtex",
    },
    'Thiago4532/mdmath.nvim',
    "ajbucci/ipynb.nvim",
    -- Using packer.nvim
    {
        'johnfrankmorgan/whitespace.nvim',
        config = function()
            require('whitespace-nvim').setup({
                -- configuration options and their defaults

                -- `highlight` configures which highlight is used to display
                -- trailing whitespace
                highlight = 'DiffDelete',

                -- `ignored_filetypes` configures which filetypes to ignore when
                -- displaying trailing whitespace
                ignored_filetypes = { 'TelescopePrompt', 'Trouble', 'help', 'dashboard' },

                -- `ignore_terminal` configures whether to ignore terminal buffers
                ignore_terminal = true,

                -- `return_cursor` configures if cursor should return to previous
                -- position after trimming whitespace
                return_cursor = true,
            })

            -- remove trailing whitespace with a keybinding
            vim.keymap.set('n', '<Leader>tw', require('whitespace-nvim').trim)
        end
    },

    "micangl/cmp-vimtex",
    "hrsh7th/cmp-calc",
 {
    'folke/flash.nvim',
    config = function()
      require('flash').setup{
        -- your flash.nvim options here, or leave empty for defaults
      }

      -- example keymaps (from flash.nvim's recommended setup)
      vim.keymap.set({'n', 'x', 'o'}, 's', function() require('flash').jump() end, { desc = 'Flash' })
      vim.keymap.set({'n', 'x', 'o'}, 'S', function() require('flash').treesitter() end, { desc = 'Flash Treesitter' })
      vim.keymap.set('o', 'r', function() require('flash').remote() end, { desc = 'Remote Flash' })
      vim.keymap.set({'o', 'x'}, 'R', function() require('flash').treesitter_search() end, { desc = 'Treesitter Search' })
      vim.keymap.set('c', '<c-s>', function() require('flash').toggle() end, { desc = 'Toggle Flash Search' })
    end
  },
}
