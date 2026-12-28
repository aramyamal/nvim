-- Shift-Space inserts a LaTeX control space "\ " inside math, a normal space elsewhere.
vim.keymap.set("i", "<S-Space>", function()
    if vim.fn["vimtex#syntax#in_mathzone"]() == 1 then
        return "\\ "
    end
    return " "
end, { buffer = true, expr = true, desc = "Control space in math" })
