--- Fast wrap: puts the closing bracket after the next expression, so a
--- bracket typed before existing code wraps it.
---
--- ```
--- (‸foo.bar(x), y      + <M-e> gives   (‸foo.bar(x)), y
--- (‸)foo.bar(x), y     + <M-e> gives   (‸foo.bar(x)), y
--- List<‸>String x      + <M-e> gives   List<‸String> x   (Java)
--- ```
---
--- The expression is found by reading the line as text, no treesitter: a
--- string, a bracket group, or a chain of names, dots, colons and the
--- groups that follow them. The wrap key (`keys.wrap`, <M-e> by default)
--- calls `M.wrap`; the name `fast_wrap` turns it off.
local closers = require("twain.closers")
local delimiters = require("twain.delimiters")

local M = {}

--- The shared brackets and quotes: what groups and strings are made of.
local OPENING, QUOTES = delimiters.BRACKETS, delimiters.QUOTES

--- Closing characters that can be moved: those of the shared brackets and of
--- the language's own pairs (`>` of generics in Java). Pairs whose halves
--- are the same (`||`, `$$`) are left out: their closer cannot be told from
--- an opener.
---@param language twain.Language
---@return table<string, true>
local function closing_chars(language)
  local closing = {}
  for open, close in pairs(vim.tbl_extend("force", {}, OPENING, language.pairs or {})) do
    if open ~= close then
      closing[close] = true
    end
  end
  return closing
end

--- End of the string literal opening at `start`: the next quote of the same
--- kind that is not escaped.
---@param text string
---@param start integer
---@return integer last 1-based, inclusive; end of text when unterminated
local function string_end(text, start)
  local quote, i = text:sub(start, start), start + 1
  while i <= #text do
    local c = text:sub(i, i)
    if c == "\\" then
      i = i + 1
    elseif c == quote then
      return i
    end
    i = i + 1
  end
  return #text
end

--- End of the bracket group opening at `start`: its matching closer, with
--- nested groups counted and strings inside skipped (`(")")` is one group).
---@param text string
---@param start integer
---@return integer last 1-based, inclusive; end of text when unbalanced
local function group_end(text, start)
  local open = text:sub(start, start)
  local close, depth, i = OPENING[open], 0, start
  while i <= #text do
    local c = text:sub(i, i)
    if QUOTES[c] then
      i = string_end(text, i)
    elseif c == open then
      depth = depth + 1
    elseif c == close then
      depth = depth - 1
      if depth == 0 then
        return i
      end
    end
    i = i + 1
  end
  return #text
end

--- End of the expression starting at `start`:
---   * a string: up to its closing quote;
---   * a bracket group: up to its closer;
---   * a chain of names and the groups after them: `foo.bar(x)[1]:baz()`;
---   * anything else (an operator): that one character.
---@param text string
---@param start integer
---@return integer last 1-based, inclusive
local function expression_end(text, start)
  local c = text:sub(start, start)
  if QUOTES[c] then
    return string_end(text, start)
  elseif OPENING[c] then
    return group_end(text, start)
  end
  local last = start - 1
  while true do
    local word_end = select(2, text:find("^[%w_%.:]+", last + 1))
    if word_end then
      last = word_end
    elseif OPENING[text:sub(last + 1, last + 1)] and last >= start then
      last = group_end(text, last + 1)
    elseif (text:byte(last + 1) or 0) >= 128 then
      -- Keep byte offsets for the buffer API, but classify the whole
      -- character. Neovim uses classes 0 and 1 for blanks/punctuation,
      -- 3 for emoji, and the other word classes for letters and ideographs.
      local char = vim.fn.strcharpart(text:sub(last + 1), 0, 1, 1)
      local class = vim.fn.charclass(char)
      if class >= 2 and class ~= 3 then
        last = last + #char
      else
        return last < start and last + #char or last
      end
    else
      return math.max(last, start)
    end
  end
end

--- The closing bracket to place, and the text after it that gets wrapped.
--- Either the closing bracket sits right after the cursor (`(‸)foo`) and is
--- moved, or the opening bracket right before the cursor was typed without
--- one (`(‸foo`, before a word nothing is paired) and it is added.
---@param line string
---@param col integer 0-based cursor column
---@param closing table<string, true> closing characters that can be moved
---@return string? close, string rest, boolean moved
local function target(line, col, closing)
  local next_char = line:sub(col + 1, col + 1)
  if closing[next_char] then
    return next_char, line:sub(col + 2), true
  end
  return OPENING[line:sub(col, col)], line:sub(col + 1), false
end

--- Wraps the expression after the cursor in the bracket just typed.
---
--- Leading blanks are skipped to find the expression; nothing happens when
--- there is none, or no bracket to place. The closer moves to right after
--- the expression and stays tracked there (`twain.closers`), so typing
--- it afterwards steps over it. The cursor does not move.
---
--- Runs as an Insert-mode mapping, not an expression one, so it may edit
--- the buffer directly; the edit is part of the insertion's undo step.
---@param language twain.Language at the cursor
function M.wrap(language)
  local row, col = unpack(vim.api.nvim_win_get_cursor(0))
  row = row - 1
  local line = vim.api.nvim_get_current_line()
  local close, rest, moved = target(line, col, closing_chars(language))
  local start = rest:find("%S")
  if not close or not start then
    return
  end
  local mark = moved and closers.after_cursor(close)
  if mark then
    closers.forget(mark)
  end
  local last = expression_end(rest, start)
  local wrapped = rest:sub(1, last) .. close .. rest:sub(last + 1)
  vim.api.nvim_buf_set_text(0, row, col, row, #line, { wrapped })
  vim.api.nvim_win_set_cursor(0, { row + 1, col })
  closers.track_at(row, col + last)
end

return M
