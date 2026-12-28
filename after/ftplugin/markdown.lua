-- Shift-Space inserts a LaTeX control space "\ " inside $...$ or $$...$$, a normal space elsewhere.
local function in_math()
    local row, col = unpack(vim.api.nvim_win_get_cursor(0))
    local lines = vim.api.nvim_buf_get_lines(0, 0, row, false)

    -- Display math: count "$$" delimiters before the cursor (callout "> " prefixes ignored).
    local displays = 0
    for i, line in ipairs(lines) do
        local text = (i == row) and line:sub(1, col) or line
        text = text:gsub("\\%$", "")
        local _, n = text:gsub("%$%$", "")
        displays = displays + n
    end
    if displays % 2 == 1 then
        return true
    end

    -- Inline math: odd number of single "$" before the cursor on this line.
    local before = lines[row]:sub(1, col):gsub("\\%$", ""):gsub("%$%$", "")
    local _, singles = before:gsub("%$", "")
    return singles % 2 == 1
end

vim.keymap.set("i", "<S-Space>", function()
    return in_math() and "\\ " or " "
end, { buffer = true, expr = true, desc = "Control space in math" })
