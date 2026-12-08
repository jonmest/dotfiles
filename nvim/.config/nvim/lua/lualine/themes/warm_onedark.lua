-- Lualine theme matching warm_onedark
local p = {
  bg       = "#1f1f1f",
  bg_mid   = "#32302f",
  fg       = "#d4d4d4",
  fg_muted = "#7a7571",
  purple   = "#c678dd",
  gold     = "#e5c07b",
  amber    = "#d19a66",
  green    = "#98c379",
  red      = "#e06c75",
}

return {
  normal = {
    a = { bg = p.purple, fg = p.bg, gui = "bold" },
    b = { bg = p.bg_mid, fg = p.fg },
    c = { bg = p.bg, fg = p.fg },
  },
  insert = {
    a = { bg = p.green, fg = p.bg, gui = "bold" },
    b = { bg = p.bg_mid, fg = p.fg },
    c = { bg = p.bg, fg = p.fg },
  },
  visual = {
    a = { bg = p.gold, fg = p.bg, gui = "bold" },
    b = { bg = p.bg_mid, fg = p.fg },
    c = { bg = p.bg, fg = p.fg },
  },
  replace = {
    a = { bg = p.red, fg = p.bg, gui = "bold" },
    b = { bg = p.bg_mid, fg = p.fg },
    c = { bg = p.bg, fg = p.fg },
  },
  command = {
    a = { bg = p.amber, fg = p.bg, gui = "bold" },
    b = { bg = p.bg_mid, fg = p.fg },
    c = { bg = p.bg, fg = p.fg },
  },
  inactive = {
    a = { bg = p.bg, fg = p.fg_muted, gui = "bold" },
    b = { bg = p.bg, fg = p.fg_muted },
    c = { bg = p.bg, fg = p.fg_muted },
  },
}
