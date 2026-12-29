-- Plugin manager: lazy.nvim (replaced pckr). Plugin specs live in lua/aramjamal/plugins/.
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
    vim.fn.system({
        "git", "clone", "--filter=blob:none", "--branch=stable",
        "https://github.com/folke/lazy.nvim.git", lazypath,
    })
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup({
    spec = { { import = "aramjamal.plugins" } },
    -- Load plugins at startup, as pckr did, unless a spec says otherwise
    -- (event, ft, cmd or keys). Colorschemes other than the active one load on demand.
    defaults = { lazy = false },
    install = { colorscheme = { vim.g.desktop_look and "material" or "moss-rose" } },
    checker = { enabled = false },          -- no automatic update checks
    change_detection = { notify = false },
    rocks = { enabled = false },            -- no plugin needs luarocks
    ui = { border = "rounded" },
})
