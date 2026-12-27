--- Everything twain asks treesitter, in one place:
---   * the buffer's parser, with a short memory of buffers that have none;
---   * keeping its tree fresh around the cursor while typing;
---   * the filetype at the cursor: inside an injected language (a ```rust
---     block in Markdown, a <script> in HTML) its filetype rather than the
---     buffer's, so that the right language decides;
---   * noticing injected languages as they appear, so their keys get mapped.
---
--- Treesitter is optional. Without a parser every function here degrades to
--- the buffer's filetype and nil, and the rules fall back on reading text.
local languages = require("twain.languages")

local M = {}

--- How long "this buffer has no parser" is trusted: looking a parser up on
--- every key press costs more than the rest of the rules, but a parser may be
--- installed while the buffer is open.
local NO_PARSER_TTL_MS = 5000

---@type table<integer, { filetype: string, until_ms: number }> per buffer
local without_parser = {}

--- The buffer's parser, or nil without one.
---
--- A missing parser is remembered for `NO_PARSER_TTL_MS` per buffer and
--- filetype: `get_parser` on a buffer without one searches the runtime path
--- every time, which would be the slowest part of a key press. Changing the
--- filetype, or waiting out the delay, asks again.
---@param bufnr integer
---@return vim.treesitter.LanguageTree?
function M.parser(bufnr)
  local filetype, now = vim.bo[bufnr].filetype, vim.uv.now()
  local known = without_parser[bufnr]
  if known and known.filetype == filetype and now < known.until_ms then
    return nil
  end
  local ok, parser = pcall(vim.treesitter.get_parser, bufnr, nil, { error = false })
  if ok and parser then
    without_parser[bufnr] = nil
    return parser
  end
  without_parser[bufnr] = {
    filetype = filetype,
    until_ms = now + NO_PARSER_TTL_MS,
  }
  return nil
end

--- Where the tree was last brought up to date: buffer, change tick and
--- cursor. One entry is enough, since typing happens at one cursor at a time.
---@type { bufnr: integer, tick: integer, row: integer, col: integer }?
local parsed_at

--- Brings the tree, and the injected trees, up to date around the cursor
--- line.
---
--- While typing the tree is stale: highlighting parses on redraw, if at all,
--- and a key press comes before the redraw. Parsing only the cursor line's
--- range is incremental and cheap, and it is skipped when neither the text
--- (change tick) nor the cursor moved since the last time. Errors are
--- swallowed: a broken tree is still a tree, and typing must never fail.
---@param parser vim.treesitter.LanguageTree
---@param bufnr integer
---@param row integer 1-based
---@param col integer 0-based
local function refresh(parser, bufnr, row, col)
  local tick = vim.api.nvim_buf_get_changedtick(bufnr)
  local last = parsed_at
  if last and last.bufnr == bufnr and last.tick == tick and last.row == row and last.col == col then
    return
  end
  pcall(parser.parse, parser, { row - 1, row })
  parsed_at = { bufnr = bufnr, tick = tick, row = row, col = col }
end

--- The current buffer's parser, up to date at the cursor, or nil without
--- one. Use this rather than `M.parser` before asking about nodes at the
--- cursor.
---@return vim.treesitter.LanguageTree?
function M.fresh_parser()
  local bufnr = vim.api.nvim_get_current_buf()
  local parser = M.parser(bufnr)
  if parser then
    local row, col = unpack(vim.api.nvim_win_get_cursor(0))
    refresh(parser, bufnr, row, col)
  end
  return parser
end

--- The filetype of a treesitter language that `languages` turns on, if any.
--- A parser language may serve several filetypes (`tsx` serves
--- `typescriptreact`); the first one turned on wins.
---@param lang string
---@return string?
local function enabled_filetype(lang)
  for _, filetype in ipairs(vim.treesitter.language.get_filetypes(lang)) do
    if languages.is_on(filetype) then
      return filetype
    end
  end
end

--- The filetype whose language applies at the cursor: the innermost injected
--- language that `languages` turns on, otherwise the buffer's filetype.
---
--- Injections that are not turned on (`comment`, `markdown_inline`, `regex`)
--- are looked through to their parent, so a ```lua block stays Lua inside a
--- comment injection. The range asked about is the character before the
--- cursor, the one the typed text continues. A buffer without a parser, or
--- with no injections, skips the lookup.
---@return string
function M.filetype_at_cursor()
  local filetype = vim.bo.filetype
  local parser = M.fresh_parser()
  if not parser or vim.tbl_isempty(parser:children()) then
    return filetype
  end
  local row, col = unpack(vim.api.nvim_win_get_cursor(0))
  local position = { row - 1, math.max(col - 1, 0), row - 1, col }
  ---@type vim.treesitter.LanguageTree?
  local tree = parser:language_for_range(position)
  while tree and tree ~= parser do
    local injected = enabled_filetype(tree:lang())
    if injected then
      return injected
    end
    tree = tree:parent()
  end
  return filetype
end

--- Parsers already watched for injections, per buffer: `on_injection` sets
--- its callbacks once per parser. A new parser (after a filetype change)
--- replaces the entry and is watched again.
---@type table<integer, vim.treesitter.LanguageTree>
local watched = {}

--- Calls `callback` with the filetype of each language that `languages` turns
--- on and that the buffer injects: the ones there now and the ones that
--- appear later (a ```rust block typed in Markdown). Once per filetype; the
--- buffer's own filetype never counts.
---
--- `twain.insert` uses it to map the keys an embedded language adds (`<`
--- of Rust generics in a Markdown buffer). New children are reported from
--- the parser's `on_child_added` callback, scheduled, since that callback
--- runs in the middle of a parse.
---@param bufnr integer
---@param callback fun(filetype: string)
function M.on_injection(bufnr, callback)
  local parser = M.parser(bufnr)
  if not parser or watched[bufnr] == parser then
    return
  end
  watched[bufnr] = parser
  local seen = { [vim.bo[bufnr].filetype] = true }
  ---@param tree vim.treesitter.LanguageTree
  local function found(tree)
    local filetype = enabled_filetype(tree:lang())
    if filetype and not seen[filetype] then
      seen[filetype] = true
      callback(filetype)
    end
  end
  ---@param tree vim.treesitter.LanguageTree
  local function each(tree)
    for _, child in pairs(tree:children()) do
      found(child)
      each(child)
    end
  end
  each(parser)
  parser:register_cbs({
    on_child_added = function(child)
      vim.schedule(function() found(child) end)
    end,
    on_detach = function() watched[bufnr] = nil end,
  }, true)
end

return M
