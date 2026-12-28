-- Obsidian Latex Suite snippets for .tex files.
-- Generated data: ~/.config/nvim/latexsuite/snippets.json (rerun convert.mjs after editing the vault's latexsnippets.js).
local ls = require("luasnip")

local function in_math()
    return vim.fn["vimtex#syntax#in_mathzone"]() == 1
end

local function in_inline()
    if not in_math() then return false end
    for _, g in ipairs(vim.fn["vimtex#syntax#stack"]()) do
        if g == "texMathZoneLI" or g == "texMathZoneTI" then return true end
    end
    return false
end

local conds = {
    math = in_math,
    text = function() return not in_math() end,
    display = function() return in_math() and not in_inline() end,
    inline = in_inline,
}

local path = vim.fn.stdpath("config") .. "/latexsuite/snippets.json"
local data = vim.json.decode(table.concat(vim.fn.readfile(path), "\n"))

local out = {}
for _, sn in ipairs(data) do
    local cond = conds[sn.mode]
    table.insert(out, ls.parser.parse_snippet({
        trig = sn.trig,
        trigEngine = sn.regex and "vim" or "plain",
        wordTrig = sn.word and not sn.regex,
        snippetType = sn.auto and "autosnippet" or "snippet",
        priority = sn.priority,
        desc = sn.desc,
        condition = cond,
        show_condition = cond,
    }, sn.body))
end

-- iden<n>: n x n identity pmatrix (a JS function in Latex Suite).
table.insert(out, ls.snippet({
    trig = [[\viden(\d)]], trigEngine = "vim", snippetType = "autosnippet",
    condition = in_math, show_condition = in_math, desc = "N x N identity matrix",
}, ls.function_node(function(_, snip)
    local n = tonumber(snip.captures[1])
    local lines = { "\\begin{pmatrix}" }
    for j = 1, n do
        local row = {}
        for i = 1, n do row[i] = (i == j) and "1" or "0" end
        lines[#lines + 1] = table.concat(row, " & ") .. (j < n and " \\\\" or "")
    end
    lines[#lines + 1] = "\\end{pmatrix}"
    return lines
end)))

return out
