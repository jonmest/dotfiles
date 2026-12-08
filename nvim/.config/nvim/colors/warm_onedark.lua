-- Warm One Dark colorscheme for Neovim
-- Matches warm neutral charcoal (#282828) with purple (#c678dd), gold (#e5c07b),
-- amber (#d19a66), sky blue (#61afef), and sage green (#98c379) accents.
vim.cmd("hi clear")
if vim.fn.exists("syntax_on") then
  vim.cmd("syntax reset")
end
vim.g.colors_name = "warm_onedark"
vim.o.background = "dark"

local hi = function(group, opts)
  vim.api.nvim_set_hl(0, group, opts)
end

-- Palette
local p = {
  bg        = "#282828",
  bg_dark   = "#1f1f1f",
  bg_light  = "#32302f",
  bg_sel    = "#3e3a37",
  bg_visual = "#473e4c",
  border    = "#3c3836",

  fg        = "#d4d4d4",
  fg_dim    = "#b8b4b0",
  fg_muted  = "#5c6370",
  fg_dark   = "#4e4a47",

  purple    = "#c678dd",
  purple_br = "#d89be8",
  gold      = "#e5c07b",
  gold_br   = "#f0cf8e",
  amber     = "#d19a66",
  amber_br  = "#e0b080",
  blue      = "#61afef",
  blue_br   = "#7cc0f7",
  green     = "#98c379",
  green_br  = "#aed492",
  red       = "#e06c75",
  red_br    = "#eb858d",
  cyan      = "#56b6c2",
  cyan_br   = "#73cbd6",
}

-- Editor UI
hi("Normal",       { fg = p.fg, bg = p.bg })
hi("NormalNC",     { fg = p.fg, bg = p.bg })
hi("NormalFloat",  { fg = p.fg, bg = p.bg_dark })
hi("FloatBorder",  { fg = p.border, bg = p.bg_dark })
hi("FloatTitle",   { fg = p.gold, bg = p.bg_dark, bold = true })
hi("Cursor",       { fg = p.bg, bg = p.purple })
hi("CursorLine",   { bg = p.bg_light })
hi("CursorColumn", { bg = p.bg_light })
hi("CursorLineNr", { fg = p.gold, bold = true })
hi("LineNr",       { fg = p.fg_dark })
hi("SignColumn",   { bg = p.bg })
hi("ColorColumn",  { bg = p.bg_light })
hi("Visual",       { bg = p.bg_visual })
hi("VisualNOS",    { bg = p.bg_visual })
hi("Search",       { fg = p.bg, bg = p.gold })
hi("IncSearch",    { fg = p.bg, bg = p.amber })
hi("CurSearch",    { fg = p.bg, bg = p.purple })
hi("Substitute",   { fg = p.bg, bg = p.amber })
hi("MatchParen",   { fg = p.purple_br, bg = p.bg_sel, bold = true })

-- Statusline, tabline & splits
hi("StatusLine",   { fg = p.fg_dim, bg = p.bg_dark })
hi("StatusLineNC", { fg = p.fg_muted, bg = p.bg_dark })
hi("TabLine",      { fg = p.fg_muted, bg = p.bg_dark })
hi("TabLineFill",  { bg = p.bg_dark })
hi("TabLineSel",   { fg = p.gold, bg = p.bg, bold = true })
hi("WinSeparator", { fg = p.border })
hi("VertSplit",    { fg = p.border })

-- Popup menu
hi("Pmenu",        { fg = p.fg_dim, bg = p.bg_dark })
hi("PmenuSel",     { fg = p.fg, bg = p.bg_sel, bold = true })
hi("PmenuSbar",    { bg = p.bg_light })
hi("PmenuThumb",   { bg = p.fg_muted })

-- Messages
hi("ErrorMsg",     { fg = p.red, bold = true })
hi("WarningMsg",   { fg = p.gold })
hi("MoreMsg",      { fg = p.green })
hi("Question",     { fg = p.blue })
hi("ModeMsg",      { fg = p.fg_dim, bold = true })

-- Diff
hi("DiffAdd",      { bg = "#2c3629" })
hi("DiffChange",   { bg = "#332f25" })
hi("DiffDelete",   { bg = "#3d2629" })
hi("DiffText",     { bg = "#473e29", bold = true })

-- Folding & special
hi("Folded",       { fg = p.fg_muted, bg = p.bg_light })
hi("FoldColumn",   { fg = p.fg_dark, bg = p.bg })
hi("NonText",      { fg = p.fg_dark })
hi("SpecialKey",   { fg = p.fg_dark })
hi("Whitespace",   { fg = p.bg_light })
hi("EndOfBuffer",  { fg = p.bg })
hi("Directory",    { fg = p.blue })
hi("Title",        { fg = p.purple, bold = true })
hi("Conceal",      { fg = p.fg_muted })

-- Core Syntax
hi("Comment",      { fg = p.fg_muted, italic = true })
hi("Constant",     { fg = p.amber })
hi("String",       { fg = p.green })
hi("Character",    { fg = p.green })
hi("Number",       { fg = p.amber })
hi("Boolean",      { fg = p.amber })
hi("Float",        { fg = p.amber })

hi("Identifier",   { fg = p.amber })
hi("Function",     { fg = p.blue })

hi("Statement",    { fg = p.purple })
hi("Conditional",  { fg = p.purple })
hi("Repeat",       { fg = p.purple })
hi("Label",        { fg = p.purple_br })
hi("Operator",     { fg = p.fg })
hi("Keyword",      { fg = p.purple })
hi("Exception",    { fg = p.purple })

hi("PreProc",      { fg = p.purple })
hi("Include",      { fg = p.purple })
hi("Define",       { fg = p.purple })
hi("Macro",        { fg = p.cyan })
hi("PreCondit",    { fg = p.purple })

hi("Type",         { fg = p.gold })
hi("StorageClass", { fg = p.purple })
hi("Structure",    { fg = p.purple })
hi("Typedef",      { fg = p.gold })

hi("Special",      { fg = p.amber })
hi("SpecialChar",  { fg = p.cyan })
hi("Tag",          { fg = p.red })
hi("Delimiter",    { fg = p.fg })
hi("Debug",        { fg = p.red })

hi("Underlined",   { fg = p.blue, underline = true })
hi("Bold",         { bold = true })
hi("Italic",       { italic = true })
hi("Ignore",       { fg = p.fg_dark })
hi("Error",        { fg = p.red, bold = true })
hi("Todo",         { fg = p.gold, bg = p.bg_light, bold = true })

-- Diagnostics
hi("DiagnosticError",          { fg = p.red })
hi("DiagnosticWarn",           { fg = p.gold })
hi("DiagnosticInfo",           { fg = p.blue })
hi("DiagnosticHint",           { fg = p.cyan })
hi("DiagnosticUnderlineError", { undercurl = true, sp = p.red })
hi("DiagnosticUnderlineWarn",  { undercurl = true, sp = p.gold })
hi("DiagnosticUnderlineInfo",  { undercurl = true, sp = p.blue })
hi("DiagnosticUnderlineHint",  { undercurl = true, sp = p.cyan })

-- LSP
hi("LspReferenceText",            { bg = p.bg_sel })
hi("LspReferenceRead",            { bg = p.bg_sel })
hi("LspReferenceWrite",           { bg = p.bg_sel, bold = true })
hi("LspInlayHint",                { fg = p.fg_muted, italic = true })
hi("LspSignatureActiveParameter", { fg = p.amber, bold = true })

-- Treesitter
hi("@variable",               { fg = p.fg })
hi("@variable.builtin",       { fg = p.red })
hi("@variable.parameter",     { fg = p.amber })
hi("@variable.member",        { fg = p.amber })
hi("@constant",               { fg = p.amber })
hi("@constant.builtin",       { fg = p.amber })
hi("@constant.macro",         { fg = p.cyan })
hi("@module",                 { fg = p.blue })
hi("@module.builtin",         { fg = p.blue })
hi("@string",                 { fg = p.green })
hi("@string.escape",          { fg = p.cyan })
hi("@string.regexp",          { fg = p.cyan_br })
hi("@string.special",         { fg = p.cyan })
hi("@character",              { fg = p.green })
hi("@number",                 { fg = p.amber })
hi("@number.float",           { fg = p.amber })
hi("@boolean",                { fg = p.amber })
hi("@function",               { fg = p.blue })
hi("@function.builtin",       { fg = p.blue })
hi("@function.call",          { fg = p.blue })
hi("@function.macro",         { fg = p.cyan })
hi("@function.method",        { fg = p.blue })
hi("@function.method.call",   { fg = p.blue })
hi("@constructor",            { fg = p.gold })
hi("@keyword",                { fg = p.purple })
hi("@keyword.function",       { fg = p.purple })
hi("@keyword.return",         { fg = p.purple })
hi("@keyword.operator",       { fg = p.purple })
hi("@keyword.import",         { fg = p.purple })
hi("@keyword.type",           { fg = p.purple })
hi("@keyword.modifier",       { fg = p.purple })
hi("@keyword.conditional",    { fg = p.purple })
hi("@keyword.repeat",         { fg = p.purple })
hi("@keyword.exception",      { fg = p.purple })
hi("@operator",               { fg = p.fg })
hi("@type",                   { fg = p.gold })
hi("@type.builtin",           { fg = p.gold })
hi("@type.definition",        { fg = p.amber })
hi("@type.qualifier",         { fg = p.purple })
hi("@punctuation.bracket",    { fg = p.fg })
hi("@punctuation.delimiter",  { fg = p.fg })
hi("@punctuation.special",    { fg = p.amber })
hi("@comment",                { fg = p.fg_muted, italic = true })
hi("@comment.todo",           { fg = p.gold, bg = p.bg_light, bold = true })
hi("@comment.note",           { fg = p.blue, bg = p.bg_light, bold = true })
hi("@comment.warning",        { fg = p.amber, bg = p.bg_light, bold = true })
hi("@comment.error",          { fg = p.red, bg = p.bg_light, bold = true })
hi("@tag",                    { fg = p.red })
hi("@tag.attribute",          { fg = p.amber })
hi("@tag.delimiter",          { fg = p.fg_dim })
hi("@attribute",              { fg = p.cyan })
hi("@property",               { fg = p.amber })
hi("@label",                  { fg = p.purple_br })
hi("@namespace",              { fg = p.blue })

-- LSP semantic tokens (align with Treesitter palette)
hi("@lsp.type.namespace",     { fg = p.blue })
hi("@lsp.type.type",          { fg = p.gold })
hi("@lsp.type.class",         { fg = p.gold })
hi("@lsp.type.struct",        { fg = p.gold })
hi("@lsp.type.enum",          { fg = p.gold })
hi("@lsp.type.enumMember",    { fg = p.gold })
hi("@lsp.type.interface",     { fg = p.gold })
hi("@lsp.type.typeParameter", { fg = p.amber })
hi("@lsp.type.parameter",     { fg = p.amber })
hi("@lsp.type.property",      { fg = p.amber })
hi("@lsp.type.variable",      { fg = p.fg })
hi("@lsp.type.function",      { fg = p.blue })
hi("@lsp.type.method",        { fg = p.blue })
hi("@lsp.type.macro",         { fg = p.cyan })
hi("@lsp.type.keyword",       { fg = p.purple })
hi("@lsp.type.comment",       { fg = p.fg_muted, italic = true })
hi("@lsp.type.string",        { fg = p.green })
hi("@lsp.type.number",        { fg = p.amber })

-- Git signs
hi("GitSignsAdd",    { fg = p.green })
hi("GitSignsChange", { fg = p.gold })
hi("GitSignsDelete", { fg = p.red })

-- Telescope
hi("TelescopeBorder",       { fg = p.border, bg = p.bg_dark })
hi("TelescopeNormal",       { fg = p.fg, bg = p.bg_dark })
hi("TelescopeSelection",    { fg = p.fg, bg = p.bg_visual, bold = true })
hi("TelescopeMatching",     { fg = p.purple_br, bold = true })
hi("TelescopePromptPrefix", { fg = p.purple })
hi("TelescopeTitle",        { fg = p.gold, bold = true })

-- NvimTree
hi("NvimTreeNormal",           { fg = p.fg_dim, bg = p.bg_dark })
hi("NvimTreeFolderName",       { fg = p.blue })
hi("NvimTreeFolderIcon",       { fg = p.gold })
hi("NvimTreeOpenedFolderName", { fg = p.blue_br })
hi("NvimTreeRootFolder",       { fg = p.purple, bold = true })
hi("NvimTreeSpecialFile",      { fg = p.amber })
hi("NvimTreeIndentMarker",     { fg = p.border })
hi("NvimTreeGitDirty",         { fg = p.gold })
hi("NvimTreeGitNew",           { fg = p.green })
hi("NvimTreeGitDeleted",       { fg = p.red })
hi("NvimTreeWinSeparator",     { fg = p.bg_dark, bg = p.bg_dark })

-- WhichKey
hi("WhichKey",          { fg = p.purple })
hi("WhichKeyGroup",     { fg = p.gold })
hi("WhichKeyDesc",      { fg = p.fg })
hi("WhichKeySeparator", { fg = p.fg_muted })
hi("WhichKeyFloat",     { bg = p.bg_dark })

-- Indent guides
hi("IndentBlanklineChar",        { fg = p.bg_light })
hi("IndentBlanklineContextChar", { fg = p.bg_sel })

-- Cmp
hi("CmpItemAbbrMatch",      { fg = p.purple_br, bold = true })
hi("CmpItemAbbrMatchFuzzy", { fg = p.purple })
hi("CmpItemKindFunction",   { fg = p.blue })
hi("CmpItemKindMethod",     { fg = p.blue })
hi("CmpItemKindVariable",   { fg = p.fg })
hi("CmpItemKindField",      { fg = p.amber })
hi("CmpItemKindProperty",   { fg = p.amber })
hi("CmpItemKindKeyword",    { fg = p.purple })
hi("CmpItemKindText",       { fg = p.fg_muted })
hi("CmpItemKindModule",     { fg = p.blue })
hi("CmpItemKindStruct",     { fg = p.gold })
hi("CmpItemKindEnum",       { fg = p.gold })
hi("CmpItemKindClass",      { fg = p.gold })
hi("CmpItemKindInterface",  { fg = p.gold })
hi("CmpItemKindConstant",   { fg = p.amber })
hi("CmpItemKindSnippet",    { fg = p.cyan })

-- Terminal ANSI colors (matches WezTerm)
vim.g.terminal_color_0  = "#3c3836"
vim.g.terminal_color_1  = p.red
vim.g.terminal_color_2  = p.green
vim.g.terminal_color_3  = p.gold
vim.g.terminal_color_4  = p.blue
vim.g.terminal_color_5  = p.purple
vim.g.terminal_color_6  = p.cyan
vim.g.terminal_color_7  = p.fg
vim.g.terminal_color_8  = p.fg_muted
vim.g.terminal_color_9  = p.red_br
vim.g.terminal_color_10 = p.green_br
vim.g.terminal_color_11 = p.gold_br
vim.g.terminal_color_12 = p.blue_br
vim.g.terminal_color_13 = p.purple_br
vim.g.terminal_color_14 = p.cyan_br
vim.g.terminal_color_15 = "#f0ece6"
