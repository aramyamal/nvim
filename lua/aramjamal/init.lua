-- On a computer set up with desktop-look (~/.config/desktop-looks/current exists), Neovim
-- follows the desktop look: see lua/aramjamal/desktop_look.lua. Everywhere else it uses
-- Moss Rose, following the system light/dark theme.
vim.g.desktop_look = vim.uv.fs_stat(vim.fn.expand("~/.config/desktop-looks/current")) ~= nil

require("aramjamal.remap")
require("aramjamal.set")
require("aramjamal.lazy")

if vim.g.desktop_look then
    require("aramjamal.desktop_look")
else
    -- Automatically adjust theme of nvim according to system theme
    local system_theme = vim.fn.system('get_theme_mode'):gsub('\n', '')
    if system_theme == "dark" then
        vim.o.background = "dark"
        vim.cmd("colorscheme moss-rose")
    else
        vim.o.background = "light"
        vim.cmd("colorscheme moss-rose")
    end
end

-- -- Automatically adjust theme of nvim according to KDE system theme
-- local function get_kde_theme()
--     -- KDE Plasma 6 uses kreadconfig6, Plasma 5 uses kreadconfig5
--     local cmd = vim.fn.executable('kreadconfig6') == 1 and 'kreadconfig6' or 'kreadconfig5'
--     local scheme = vim.fn.system(cmd .. ' --file kdeglobals --group General --key ColorScheme')
--     scheme = scheme:gsub('\n', '')
--     return scheme
-- end
--
-- local scheme = get_kde_theme()
--
-- if scheme:lower():find("dark") then
--     vim.o.background = "dark"
-- else
--     vim.o.background = "light"
-- end
--
-- vim.cmd("colorscheme zenwritten")
