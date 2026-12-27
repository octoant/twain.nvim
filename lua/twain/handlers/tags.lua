--- Markup tags, in languages that have `tags`: typing `>` that ends an
--- opening tag adds its closing tag, and <CR> between the two puts the
--- closing tag on its own line.
---
--- ```html
--- <div class="a"‸      + `>`   gives   <div class="a">‸</div>
--- <div>‸</div>         + <CR>  gives   <div>
---                                        ‸
---                                      </div>
--- ```
---
--- The mechanism is the same in every markup language: reading the opening
--- tag from the text before the cursor, without treesitter, so it works in
--- a file that does not parse yet. What differs between languages is data
--- (`twain.Tags`): the elements that have no closing tag (`void`),
--- fragments, whether `<` after a word is a tag (`after_word`), the comment
--- delimiters. HTML, Vue, JSX and TSX set them in their language files.
local delimiters = require("twain.delimiters")
local keycodes = require("twain.keycodes")

local M = {}

--- Whether the attributes typed after a tag name leave the tag open at their
--- end, so that the `>` being typed ends it:
---   * no `>` outside quotes and `{...}` (JSX expressions): the tag would
---     already be closed (`<a>b`);
---   * no quote or brace left open: `>` would be part of a value
---     (`<a title="x`);
---   * not self-closing: `<br /` + `>` adds nothing.
---@param attributes string
---@return boolean
local function still_open(attributes)
  local quote, depth = nil, 0
  for char in attributes:gmatch(".") do
    if quote then
      quote = char ~= quote and quote or nil
    elseif delimiters.QUOTES[char] then
      quote = char
    elseif char == "{" then
      depth = depth + 1
    elseif char == "}" then
      depth = depth - 1
    elseif char == ">" and depth == 0 then
      return false
    end
  end
  return not quote and depth == 0 and not attributes:match("/%s*$")
end

--- The name of the opening tag the cursor ends, as typed (case kept).
---
--- `<div class="a"` gives "div", `<my-el` gives "my-el", `<Foo.Bar` gives
--- "Foo.Bar"; a bare `<` gives "" where `fragments` are on. Nil when the text
--- before the cursor does not end inside an opening tag: a closing tag
--- (`</div`), a comparison (`a < b`), type parameters (`<T,`: only a blank or
--- `/` may follow the name), or, with `after_word = false`, a type argument
--- (`useState<T`). Looks for the last `<` that starts an open tag,
--- scanning back from the cursor along the line.
---@param before string line text before the cursor
---@param tags twain.Tags
---@return string?
function M.open_tag(before, tags)
  for start = #before, 1, -1 do
    if before:byte(start) == 60 then -- "<"
      local name, attributes = before:sub(start + 1):match("^([%a][%w%-%.:_]*)(.*)$")
      if not name and tags.fragments and start == #before then
        name, attributes = "", ""
      end
      local after_word = tags.after_word == false and before:sub(start - 1, start - 1):match("[%w_%)%]]")
      local is_tag = name and (attributes == "" or attributes:match("^[%s/]"))
      if is_tag and not after_word and still_open(attributes) then
        return name
      end
    end
  end
end

--- Whether the cursor is inside a comment, where `>` adds nothing:
--- treesitter says so, or, without a parser, a comment of the language
--- (`tags.comment`, `<!--` ... `-->`) opened before the cursor on the line
--- is not closed yet. A comment spanning lines is only seen by treesitter.
---@param ctx twain.Context
---@param comment? string[] opening and closing delimiters
---@return boolean
local function in_comment(ctx, comment)
  if ctx.syntax == "comment" then
    return true
  end
  if not comment then
    return false
  end
  local opened = ctx.before:match(".*()" .. vim.pesc(comment[1]))
  return opened ~= nil and not ctx.before:find(comment[2], opened, true)
end

--- Whether the tag the cursor ends already has its closing tag right after
--- the cursor: `<b‸</b>`. In `<div><div‸</div>` that closing tag belongs to
--- the outer element, so the closing tags after the cursor must outnumber
--- the elements of that name still open before it. Counts on the cursor line
--- only.
---@param ctx twain.Context
---@param name string
---@param closing string `</name>`
---@return boolean
local function already_closed(ctx, name, closing)
  if not vim.startswith(ctx.after, closing) then
    return false
  end
  local function count(text, pattern) return select(2, text:gsub(pattern, "")) end
  local opening_pattern = "<" .. vim.pesc(name) .. "%f[^%w%-%.:_]"
  local closing_pattern = vim.pesc(closing)
  local outer = count(ctx.before, opening_pattern) - 1 - count(ctx.before, closing_pattern)
  return count(ctx.after, closing_pattern) > outer
end

--- `>` that ends an opening tag adds the closing tag after the cursor.
---
--- Nothing is added when the element has none (`void`, compared in
--- lowercase, so `<BR>` counts), when its closing tag is already right
--- after the cursor, or inside a comment. Then `>` is typed alone.
---@type twain.Handler
M.close_tag = {
  name = "close_tag",
  handle = function(ctx)
    local tags = ctx.language.tags
    if not tags or ctx.open ~= ">" or in_comment(ctx, tags.comment) then
      return
    end
    local name = M.open_tag(ctx.before, tags)
    if not name or vim.tbl_contains(tags.void or {}, name:lower()) then
      return
    end
    local closing = "</" .. name .. ">"
    if already_closed(ctx, name, closing) then
      return
    end
    return ">" .. closing .. keycodes.left(#closing)
  end,
}

--- The keys of a tag split: the bracket split, then a fix of the indent.
local SPLIT = keycodes.SPLIT .. keycodes.lua("require('twain.handlers.tags').indent_split()")

--- After a split, indents the line between the tags one level deeper than
--- the opening tag, and the closing tag as deep as the opening one. Indent
--- expressions for JSX and some HTML setups get tags wrong, so the result is
--- set here rather than left to them. One level is a 'shiftwidth' of
--- spaces, or a tab without 'expandtab'. The cursor goes to the end of the
--- middle line. Runs through `<Cmd>` once the split's keys are typed.
function M.indent_split()
  local row = vim.api.nvim_win_get_cursor(0)[1]
  local opening = vim.api.nvim_buf_get_lines(0, row - 2, row - 1, false)[1]
  local base = opening:match("^%s*")
  local inner = base .. (vim.bo.expandtab and (" "):rep(vim.fn.shiftwidth()) or "\t")
  local closing = vim.api.nvim_buf_get_lines(0, row, row + 1, false)[1]
  vim.api.nvim_buf_set_lines(0, row - 1, row + 1, false, { inner, base .. closing:gsub("^%s*", "") })
  vim.api.nvim_win_set_cursor(0, { row, #inner })
end

--- <CR> between an opening and a closing tag, `<div>‸</div>`, puts the
--- closing tag on its own line and the cursor on an indented line between.
--- Any `>` followed by `</` counts; the two tags need not match.
---@type twain.Handler
M.split_tag = {
  name = "split_tag",
  handle = function(ctx)
    if ctx.language.tags and ctx.prev == ">" and ctx.after:match("^</") then
      return SPLIT
    end
  end,
}

return M
