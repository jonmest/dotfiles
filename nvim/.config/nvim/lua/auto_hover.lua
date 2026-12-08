-- VS Code-style automatic hover docs.
--
-- Two triggers, both sending the same textDocument/hover request as `E`:
--   * mouse: rest the mouse on a symbol for DELAY_MS (needs 'mousemoveevent').
--     Also lists diagnostics under the mouse, since tiny-inline-diagnostic
--     only follows the cursor.
--   * cursor: leave the cursor still on a symbol in normal mode. Docs only;
--     tiny-inline-diagnostic already shows the cursor line's diagnostics.
-- Each can be toggled at runtime (see M.toggle).

local api = vim.api
local M = {}

local DELAY_MS = 500
local HOVER = "textDocument/hover"

M.enabled = { mouse = true, cursor = true }

local mouse_timer = assert(vim.uv.new_timer())
local cursor_timer = assert(vim.uv.new_timer())
local float_win -- the auto-hover window currently shown, if any
local shown_key -- symbol the current float belongs to
local generation = 0 -- bumped on every trigger so slow responses are dropped

local function close()
  if float_win and api.nvim_win_is_valid(float_win) then
    api.nvim_win_close(float_win, true)
  end
  float_win, shown_key = nil, nil
end

-- Identify the symbol at (row, col) so moving within one word doesn't
-- re-request. Returns nil over whitespace or past the end of the line.
local function symbol_key(buf, row, col)
  local line = api.nvim_buf_get_lines(buf, row, row + 1, false)[1]
  if not line or col >= #line then return end
  local ch = line:sub(col + 1, col + 1)
  if ch:match("%s") then return end
  local start = col
  if ch:match("[%w_]") then
    while start > 0 and line:sub(start, start):match("[%w_]") do
      start = start - 1
    end
  end
  return ("%d:%d:%d"):format(buf, row, start)
end

-- Don't replace a hover the user opened by hand (`E`), or pop up while
-- they're inside a float.
local function busy()
  local cur = api.nvim_get_current_win()
  if api.nvim_win_get_config(cur).relative ~= "" then return true end
  local manual = vim.b.lsp_floating_preview
  return manual and manual ~= float_win and api.nvim_win_is_valid(manual)
end

local function diagnostic_lines(buf, row, col)
  local lines = {}
  for _, d in ipairs(vim.diagnostic.get(buf, { lnum = row })) do
    local end_col = d.end_lnum and d.end_lnum > row and math.huge or math.max(d.end_col or 0, d.col + 1)
    if col >= d.col and col < end_col then
      local sev = vim.diagnostic.severity[d.severity] or "INFO"
      local src = d.source and (" (" .. d.source .. ")") or ""
      lines[#lines + 1] = ("**%s**%s: %s"):format(sev, src, d.message:gsub("\n", " "))
    end
  end
  return lines
end

local function show(buf, row, col, key, opts)
  generation = generation + 1
  local gen = generation
  if busy() or not api.nvim_buf_is_valid(buf) then return end

  local contents = opts.diagnostics and diagnostic_lines(buf, row, col) or {}
  local function render()
    if gen ~= generation or #contents == 0 or busy() then return end
    close()
    local _, win = vim.lsp.util.open_floating_preview(contents, "markdown", {
      border = "rounded",
      focus = false,
      focus_id = "auto_hover",
      relative = opts.relative,
      max_width = 80,
      max_height = 20,
    })
    float_win, shown_key = win, key
  end

  if #vim.lsp.get_clients({ bufnr = buf, method = HOVER }) == 0 then
    return render()
  end

  local line = api.nvim_buf_get_lines(buf, row, row + 1, false)[1] or ""
  vim.lsp.buf_request_all(buf, HOVER, function(client)
    return {
      textDocument = { uri = vim.uri_from_bufnr(buf) },
      position = { line = row, character = vim.str_utfindex(line, client.offset_encoding, col, false) },
    }
  end, function(results)
    for _, res in pairs(results) do
      local md = res.result and res.result.contents
        and vim.lsp.util.convert_input_to_markdown_lines(res.result.contents) or {}
      if #md > 0 and not (#md == 1 and md[1] == "") then
        if #contents > 0 then contents[#contents + 1] = "---" end
        vim.list_extend(contents, md)
      end
    end
    render()
  end)
end

local function on_mouse_move()
  mouse_timer:stop()
  if not M.enabled.mouse then return end
  local pos = vim.fn.getmousepos()
  if pos.winid == float_win then return end -- reading/scrolling the float
  if pos.winid == 0 or pos.line == 0 then return close() end
  local buf = api.nvim_win_get_buf(pos.winid)
  local row, col = pos.line - 1, pos.column - 1
  local key = symbol_key(buf, row, col)
  if key and key == shown_key and float_win and api.nvim_win_is_valid(float_win) then return end
  close()
  if not key then return end
  mouse_timer:start(DELAY_MS, 0, vim.schedule_wrap(function()
    show(buf, row, col, key, { relative = "mouse", diagnostics = true })
  end))
end

local function on_cursor_moved()
  cursor_timer:stop()
  if not M.enabled.cursor then return end
  cursor_timer:start(DELAY_MS, 0, vim.schedule_wrap(function()
    if api.nvim_get_mode().mode ~= "n" then return end
    local buf = api.nvim_get_current_buf()
    local cur = api.nvim_win_get_cursor(0)
    local row, col = cur[1] - 1, cur[2]
    local key = symbol_key(buf, row, col)
    if key then show(buf, row, col, key, { relative = "cursor", diagnostics = false }) end
  end))
end

function M.toggle(kind)
  M.enabled[kind] = not M.enabled[kind]
  if not M.enabled[kind] then close() end
  vim.notify(("Auto hover (%s): %s"):format(kind, M.enabled[kind] and "on" or "off"))
end

function M.setup()
  vim.o.mousemoveevent = true
  vim.keymap.set("n", "<MouseMove>", on_mouse_move, { silent = true, desc = "Hover docs under mouse" })
  api.nvim_create_autocmd("CursorMoved", {
    group = api.nvim_create_augroup("auto_hover", { clear = true }),
    callback = on_cursor_moved,
  })
end

return M
