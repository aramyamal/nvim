-- Only loaded on a computer set up with desktop-look (~/.config/desktop-looks/current,
-- written by ~/.local/bin/desktop-look): Neovim then follows the desktop look instead of
-- the default Moss Rose setup in lua/aramjamal/init.lua.

-- Clear the editor background colour from every highlight group (editor,
-- Telescope, floats, ...); groups with their own colours keep them. Used in
-- both looks so kitty's background (Zephyr glass / XP white) shows behind Neovim.
local editor_bg
function _G.clear_editor_bg()
    editor_bg = vim.api.nvim_get_hl(0, { name = "Normal", link = false }).bg or editor_bg
    for name in pairs(vim.api.nvim_get_hl(0, {})) do
        local h = vim.api.nvim_get_hl(0, { name = name, link = false })
        if h.bg and h.bg == editor_bg then
            h.bg, h.ctermbg = nil, nil
            vim.api.nvim_set_hl(0, name, h)
        end
    end
    for _, g in ipairs({ "LineNr", "SignColumn", "FoldColumn", "CursorLineNr" }) do
        local h = vim.api.nvim_get_hl(0, { name = g, link = false })
        h.bg, h.ctermbg = nil, nil
        vim.api.nvim_set_hl(0, g, h)
    end
end
-- plugins like Telescope set their colours when they first load: clear again then
vim.api.nvim_create_autocmd("User", {
    pattern = "LazyLoad",
    callback = function()
        vim.schedule(clear_editor_bg)
    end,
})

-- Colorscheme follows the desktop look (~/.config/desktop-looks/current, set by
-- desktop-look): "modern" = Material "darker", anything else = Material "lighter".
-- desktop-look also calls this in running instances via `nvim --server`.
function _G.apply_look()
    local f = io.open(vim.fn.expand("~/.config/desktop-looks/current"))
    local look = f and f:read("*l") or "xp"
    if f then f:close() end
    if look == "modern" then
        vim.o.background = "dark"
        vim.g.material_style = "darker"
        vim.cmd("colorscheme material")
        -- no editor background in Zephyr: kitty's see-through glass shows through
        clear_editor_bg()
    else
        vim.o.background = "light"
        vim.g.material_style = "lighter"
        vim.cmd("colorscheme material")
        -- no editor background in XP either: kitty's XP white (#FFFFFF, like Dolphin's file view) shows through
        clear_editor_bg()
    end
    -- start-screen logo in the cursor colour (sage in Zephyr, XP blue in XP)
    local cursor = vim.api.nvim_get_hl(0, { name = "Cursor", link = false }).bg
    if cursor then
        vim.api.nvim_set_hl(0, "SnacksDashboardHeader", { fg = cursor })
        -- menu text, icons and the "loaded" line in the same colour as the logo
        for _, g in ipairs({ "SnacksDashboardDesc", "SnacksDashboardIcon",
                             "SnacksDashboardSpecial", "SnacksDashboardFooter" }) do
            vim.api.nvim_set_hl(0, g, { fg = cursor })
        end
    end
    return look
end
apply_look()
