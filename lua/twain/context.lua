--- The context of a key press: everything rules and handlers look at to
--- decide. The character typed and its partner, the text on each side of
--- the cursor, the identifier right before it, the language at the cursor
--- and, on demand, syntax there and the lines around.
---
--- A context is built for every key press, so it must be cheap. The plain
--- fields come from the cursor line alone. The expensive ones (asking
--- treesitter for the node at the cursor, reading 200 lines for brace
--- matching) are lazy: a metatable computes them on first access and
--- stores them with `rawset`, so a decision that never looks at the syntax
--- never pays for it, and one that does pays once.
local treesitter = require("twain.treesitter")

local M = {}

--- What a rule or handler sees. Fields marked lazy are computed the first
--- time they are read. All columns and texts are bytes, as Neovim gives
--- them: `prev` and `next` are single bytes, which is enough for the ASCII
--- characters twain pairs.
---@class twain.Context
---@field open string the character typed (`(`, `"`), "" for a key such as <CR> or <BS>
---@field close string its closing partner (`)`, `"`), "" for a key
---@field kind "bracket"|"quote"|"key" a bracket has a different partner, a quote is its own partner, a key has none
---@field before string text of the line before the cursor
---@field after string text of the line after the cursor
---@field prev string the byte before the cursor, "" at the start of the line
---@field next string the byte after the cursor, "" at the end of the line
---@field word string the identifier (`[%w_]+`) that ends right at the cursor, "" if none
---@field filetype string the filetype at the cursor: an injected language's (a ```` ```rust ```` block in Markdown), or else the buffer's
---@field language twain.Language the resolved language of that filetype (`twain.languages.get`)
---@field syntax "string"|"comment"|false lazy: whether the cursor is in a string or a comment according to treesitter; false in code and without a parser
---@field has_parser boolean lazy: whether the buffer has a treesitter parser
---@field string_quote string|false lazy: the quote (`"` or `'`) of the one-line string around the cursor; false outside one, and for triple-quoted, multi-line or bracketed strings
---@field string_prefix string lazy: the letters right before that quote (`f`, `u8`, `R`), "" if none
---@field lines_above string lazy: up to 100 lines above the cursor line, joined with "\n"
---@field lines_below string lazy: up to 100 lines below the cursor line, joined with "\n"

-- Treesitter node types differ from grammar to grammar (`string`,
-- `string_literal`, `raw_string_literal`, `template_string`, `char_literal`,
-- `line_comment`, ...), so they are matched by substring rather than by
-- name: one list then covers every language without knowing any of them.

--- Substrings of node types that are string literals.
local STRING_TYPES = { "string", "char", "template", "heredoc", "raw_" }
--- Substrings of node types that are comments.
local COMMENT_TYPES = { "comment" }
--- Substrings of node types that are code inside a string: `{x}` in an
--- f-string, `${x}` in a template literal, the space between the adjacent
--- literals of a `concatenated_string` (`"a" "b"`). Found before the string
--- around them, they make the cursor count as code.
local CODE_TYPES = {
  "interpolation",
  "substitution",
  "template_substitution",
  "format_expression",
  "concatenated",
}
--- How many ancestors of the node at the cursor are looked at. A string or
--- comment is always close to the leaves; going further up would only find
--- statements and blocks, and cost time.
local MAX_DEPTH = 6

--- Whether a node type contains one of the substrings (plain find, no
--- patterns).
---@param node_type string
---@param patterns string[] plain substrings
---@return boolean
local function type_matches(node_type, patterns)
  for _, pattern in ipairs(patterns) do
    if node_type:find(pattern, 1, true) then
      return true
    end
  end
  return false
end

--- The innermost meaningful syntax around the cursor: string, comment or
--- code (nil).
---
--- Looks at the node that ends right before the cursor (column - 1), since
--- the character being typed goes after it: at `"ab‸"` that node is the
--- string's content. Injections are included, so a Lua string inside a
--- Markdown code block is found. Walks up at most `MAX_DEPTH` ancestors and
--- stops at the first one that is code inside a string, a comment or a
--- string. For a string it also returns the outermost string node, whose
--- range starts at the opening quote (`quote_of` reads it).
---
--- The tree is brought up to date with the cursor line first
--- (`treesitter.fresh_parser`). No parser gives `nil, false`: the rules then
--- fall back on counting quotes. A failing
--- `get_node` (rare, during edits) gives `nil, true`: code.
---@return ("string"|"comment")?, boolean has_parser, TSNode? string_node
local function syntax_at_cursor()
  if not treesitter.fresh_parser() then
    return nil, false
  end
  local row, col = unpack(vim.api.nvim_win_get_cursor(0))
  local ok, node = pcall(vim.treesitter.get_node, {
    pos = { row - 1, math.max(col - 1, 0) },
    ignore_injections = false,
  })
  if not ok then
    return nil, true
  end
  local depth = 0
  while node and depth < MAX_DEPTH do
    local node_type = node:type()
    if type_matches(node_type, CODE_TYPES) then
      return nil, true -- `{...}` inside an f-string or a template is code again
    elseif type_matches(node_type, COMMENT_TYPES) then
      return "comment", true
    elseif type_matches(node_type, STRING_TYPES) then
      -- `string_content` sits inside `string`: the quotes belong to the outer
      -- node, so climb to the last ancestor that is still a string
      local parent = node:parent()
      -- stylua: ignore
      while
        parent
        and type_matches(parent:type(), STRING_TYPES)
        and not type_matches(parent:type(), CODE_TYPES)
      do
        node, parent = parent, parent:parent()
      end
      return "string", true, node
    end
    node, depth = node:parent(), depth + 1
  end
  return nil, true
end

--- The quote and prefix of a plain one-line string node: `"..."` or `'...'`,
--- after optional letters such as `f`, `b`, `u8` or `R`.
---
--- Nil for strings that <CR> cannot split by closing and reopening them:
--- multi-line strings, triple-quoted ones (`"""..."""`) and strings without
--- a quote at their start (`[[...]]` in Lua, `` `...` ``). Whether a prefix
--- makes the string raw, so that splitting would change its meaning, is the
--- language's business (`raw_string_prefixes`), not this function's.
---@param node TSNode
---@return string? quote, string? prefix
local function quote_of(node)
  local start_row, start_col, end_row, end_col = node:range()
  if start_row ~= end_row then
    return nil
  end
  -- Right after the closing quote the cursor is outside the string
  if vim.api.nvim_win_get_cursor(0)[2] >= end_col then
    return nil
  end
  local line = vim.api.nvim_buf_get_lines(0, start_row, start_row + 1, false)[1] or ""
  local prefix, quote = line:sub(start_col + 1):match("^(%a*)([\"'])")
  if not quote then
    return nil
  end
  local opening = line:sub(start_col + #prefix + 1, start_col + #prefix + 3)
  if opening == quote:rep(3) then
    return nil
  end
  return quote, prefix
end

--- Fills the four lazy syntax fields at once (`syntax`, `has_parser`,
--- `string_quote`, `string_prefix`): they come from the same treesitter
--- lookup, so reading any one of them computes them all.
---@param ctx twain.Context
local function compute_syntax(ctx)
  local syntax, has_parser, string_node = syntax_at_cursor()
  rawset(ctx, "syntax", syntax or false)
  rawset(ctx, "has_parser", has_parser)
  local quote, prefix
  if string_node then
    quote, prefix = quote_of(string_node)
  end
  rawset(ctx, "string_quote", quote or false)
  rawset(ctx, "string_prefix", prefix or "")
end

--- Lines read on each side of the cursor line for brace matching. Balanced
--- code cancels out, so the window only bounds the cost; treesitter is not
--- used here because a stray bracket is exactly what breaks its tree.
local BLOCK_LINES = 100

local function compute_block(ctx)
  local row = vim.api.nvim_win_get_cursor(0)[1] - 1
  local above = vim.api.nvim_buf_get_lines(0, math.max(row - BLOCK_LINES, 0), row, false)
  local below = vim.api.nvim_buf_get_lines(0, row + 1, row + 1 + BLOCK_LINES, false)
  rawset(ctx, "lines_above", table.concat(above, "\n"))
  rawset(ctx, "lines_below", table.concat(below, "\n"))
end

--- How to compute each lazy field. Each function fills the field (and its
--- siblings) on the context with `rawset`, then reads it back: from then on
--- the field is a plain value and the metatable is no longer asked.
local LAZY = {
  syntax = function(ctx)
    compute_syntax(ctx)
    return ctx.syntax
  end,
  has_parser = function(ctx)
    compute_syntax(ctx)
    return ctx.has_parser
  end,
  string_quote = function(ctx)
    compute_syntax(ctx)
    return ctx.string_quote
  end,
  string_prefix = function(ctx)
    compute_syntax(ctx)
    return ctx.string_prefix
  end,
  lines_above = function(ctx)
    compute_block(ctx)
    return ctx.lines_above
  end,
  lines_below = function(ctx)
    compute_block(ctx)
    return ctx.lines_below
  end,
}

--- A context for the text of a line and the cursor in it, wherever the line
--- comes from: the buffer (`M.new`) or the command line (`M.cmdline`).
---
--- `kind` follows from the pair: no pair is a key, the same character twice
--- is a quote, two different ones a bracket. Reading a field that is not
--- set falls through to `LAZY`, which computes it, or gives nil for an
--- unknown field.
---@param pair string two characters, e.g. "()", or "" for a key such as <CR>
---@param filetype string at the cursor
---@param language twain.Language of that filetype
---@param line string
---@param col integer 0-based byte column of the cursor
---@return twain.Context
local function new(pair, filetype, language, line, col)
  local open, close = pair:sub(1, 1), pair:sub(2, 2)
  local before, after = line:sub(1, col), line:sub(col + 1)
  -- stylua: ignore
  local ctx = {
    open     = open,
    close    = close,
    kind     = pair == "" and "key" or open == close and "quote" or "bracket",
    before   = before,
    after    = after,
    prev     = before:sub(-1),
    next     = after:sub(1, 1),
    word     = before:match("[%w_]+$") or "",
    filetype = filetype,
    language = language,
  }
  return setmetatable(ctx, {
    __index = function(t, key)
      local compute = LAZY[key]
      return compute and compute(t)
    end,
  })
end

--- Context at the cursor in the current window and buffer. The filetype and
--- language are passed in, because the language at the cursor may be an
--- injected one (`engine.at_cursor` finds it).
---@param pair string two characters, e.g. "()", or "" for a key such as <CR>
---@param filetype string at the cursor
---@param language twain.Language of that filetype
---@return twain.Context
function M.new(pair, filetype, language)
  local col = vim.api.nvim_win_get_cursor(0)[2]
  return new(pair, filetype, language, vim.api.nvim_get_current_line(), col)
end

--- Context at the cursor on the command line: plain text, no syntax and no
--- lines around it. The lazy fields are set to their empty values up front,
--- so nothing ever asks treesitter or the buffer about the command line.
--- The filetype is "" and the language empty: only the shared rules apply.
---@param pair string two characters, e.g. "()", or "" for a key such as <BS>
---@return twain.Context
function M.cmdline(pair)
  local ctx = new(pair, "", {}, vim.fn.getcmdline(), vim.fn.getcmdpos() - 1)
  for key, value in pairs({
    syntax = false,
    has_parser = false,
    string_quote = false,
    string_prefix = "",
    lines_above = "",
    lines_below = "",
  }) do
    rawset(ctx, key, value)
  end
  return ctx
end

return M
