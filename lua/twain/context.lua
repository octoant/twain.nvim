--- The context of a key press: everything rules and handlers look at to
--- decide. The character typed and its partner, the text on each side of the
--- cursor, the identifier right before it and, on demand, the syntax there
--- and the lines around.
---
--- A context is built for every key press, so it must be cheap. The plain
--- fields come from the cursor line alone. The expensive ones (asking
--- treesitter for the node at the cursor, reading 200 lines for brace
--- matching) are lazy: a metatable computes them on first access and
--- stores them with `rawset`, so a decision that never looks at the syntax
--- never pays for it, and one that does pays once.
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
---@field filetype string the filetype at the cursor: the buffer's
---@field syntax "string"|"comment"|false lazy: whether the cursor is in a string or a comment; always false until twain reads syntax
---@field has_parser boolean lazy: whether a parser can tell the syntax; always false for now
---@field lines_above string lazy: up to 100 lines above the cursor line, joined with "\n"
---@field lines_below string lazy: up to 100 lines below the cursor line, joined with "\n"

--- Fills the lazy syntax fields. There is no syntax yet: the cursor is always
--- in code, and the rules read the text alone.
---@param ctx twain.Context
local function compute_syntax(ctx)
  rawset(ctx, "syntax", false)
  rawset(ctx, "has_parser", false)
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
--- comes from.
---
--- `kind` follows from the pair: no pair is a key, the same character twice
--- is a quote, two different ones a bracket. Reading a field that is not
--- set falls through to `LAZY`, which computes it, or gives nil for an
--- unknown field.
---@param pair string two characters, e.g. "()", or "" for a key such as <CR>
---@param filetype string at the cursor
---@param line string
---@param col integer 0-based byte column of the cursor
---@return twain.Context
local function new(pair, filetype, line, col)
  local open, close = pair:sub(1, 1), pair:sub(2, 2)
  local before, after = line:sub(1, col), line:sub(col + 1)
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
  }
  return setmetatable(ctx, {
    __index = function(t, key)
      local compute = LAZY[key]
      return compute and compute(t)
    end,
  })
end

--- Context at the cursor in the current window and buffer.
---@param pair string two characters, e.g. "()", or "" for a key such as <CR>
---@param filetype string at the cursor
---@return twain.Context
function M.new(pair, filetype)
  local col = vim.api.nvim_win_get_cursor(0)[2]
  return new(pair, filetype, vim.api.nvim_get_current_line(), col)
end

return M
