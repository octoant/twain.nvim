--- The <CR> handlers every language has. Each is shared code that acts only
--- where the language has the data it needs, and reads its values from
--- there:
---   * `split_tag` (`tags`): <CR> between two tags splits them;
---   * `split_string` (`string_concat`): <CR> in a one-line string splits
---     it in two, joined by the language's operator;
---   * `close_block` (`block_end`): <CR> after a line that opens a block
---     adds its `end`;
---   * `close_doc_comment` (`doc_comment`): <CR> after `/**` adds ` */`.
---
--- Order of the `enter` phase: handlers added with `add_handler`, then the
--- language's own (`language.enter`), then these. When none takes the key,
--- the shared behavior runs: between a bracket pair the closer goes on its
--- own line, elsewhere a plain <CR>.
---
--- The keys returned go through an expression mapping, so new lines come
--- from typed <CR>s and get Vim's indent; nothing here sets indent itself,
--- except the tag split (see `twain.handlers.tags`).
local keycodes = require("twain.keycodes")

local M = {}

--- The first line below the cursor line that is not blank, or "": where an
--- `end` or a ` */` that is already there would be.
---@param ctx twain.Context
---@return string
local function next_code_line(ctx)
  for line in (ctx.lines_below .. "\n"):gmatch("(.-)\n") do
    if line:match("%S") then
      return line
    end
  end
  return ""
end

--- The leading whitespace of a line.
---@param line string
---@return string
local function indent_of(line) return line:match("^%s*") end

--- Whether the text matches at least one of the Lua patterns; false for a
--- nil or empty list.
---@param text string
---@param patterns string[]?
---@return boolean
local function matches_any(text, patterns)
  for _, pattern in ipairs(patterns or {}) do
    if text:match(pattern) then
      return true
    end
  end
  return false
end

--- <CR> inside a one-line string splits it in two, joined by the language's
--- operator (`language.string_concat`):
---
--- ```lua
--- x = "abc‸def"   <CR> gives   x = "abc" ..
---                              "‸def"
--- ```
---
--- An empty operator relies on adjacent literals being joined (C, C++). It
--- only acts in a string treesitter knows (`ctx.string_quote`): a plain
--- one-line string whose quote is in `string_concat.quotes` (default `"`
--- and `'`). It leaves alone raw strings (`raw_string_prefixes`), where
--- the split would change the text, and a cursor right after a backslash,
--- where the closing quote would be escaped.
---@type twain.Handler
local split_string = {
  name = "split_string",
  handle = function(ctx)
    local concat = ctx.language.string_concat
    if not concat then
      return
    end
    local quote = ctx.syntax == "string" and ctx.string_quote
    local raw = vim.tbl_contains(ctx.language.raw_string_prefixes or {}, ctx.string_prefix)
    if not quote or raw or ctx.prev == "\\" or not vim.tbl_contains(concat.quotes or { '"', "'" }, quote) then
      return
    end
    local join = concat.operator == "" and "" or " " .. concat.operator
    return quote .. join .. keycodes.CR .. quote
  end,
}

--- <CR> at the end of a line that opens a block adds its closing keyword
--- below, with the cursor on an indented line in between
--- (`language.block_end`).
---
--- The line, with trailing blanks trimmed, must match one of `after` and
--- none of `not_after`; the cursor must be at its end, in code. Nothing is
--- added when the block is already closed: the next non-blank line has the
--- same indent and starts with the keyword (`end`, but not `endif`).
---
--- ```lua
--- if x then‸      <CR> gives   if x then
---                                ‸
---                              end
--- ```
---@type twain.Handler
local close_block = {
  name = "close_block",
  handle = function(ctx)
    local block = ctx.language.block_end
    if not block or ctx.after:match("%S") or ctx.syntax then
      return
    end
    local line = ctx.before:gsub("%s+$", "")
    if not matches_any(line, block.after) or matches_any(line, block.not_after) then
      return
    end
    local below = next_code_line(ctx)
    local closed = indent_of(below) == indent_of(line) and below:match("^%s*" .. vim.pesc(block.text) .. "%f[^%w_]")
    if not closed then
      return keycodes.CR .. block.text .. keycodes.OPEN_ABOVE
    end
  end,
}

--- Whether Vim continues the comment itself on <CR>: 'formatoptions' has `r`
--- and 'comments' has the comment's middle part as `mb:*` (most C-like
--- ftplugins). Then Vim types the leader, and twain must not type it too.
---@param leader string
---@return boolean
local function continues_comments(leader)
  return vim.bo.formatoptions:find("r", 1, true) ~= nil
    and vim.bo.comments:find("mb:" .. vim.trim(leader), 1, true) ~= nil
end

--- <CR> right after a doc comment opener (`/**`) adds its closing part
--- (` */`) below, with the cursor on a leader line (` * `) in between
--- (`language.doc_comment`).
---
--- ```c
--- /**‸   <CR> gives   /**
---                      * ‸
---                      */
--- ```
---
--- The opener must be alone on the line and the cursor at its end. Nothing
--- is added when the next non-blank line already starts with the leader:
--- the comment is open below, and probably closed. Where Vim continues
--- comments itself (`continues_comments`), its leaders are used: after one,
--- typing the last character of the closer (`/`) is enough, Vim's own
--- 'comments' end part completes ` */`.
---@type twain.Handler
local close_doc_comment = {
  name = "close_doc_comment",
  handle = function(ctx)
    local doc = ctx.language.doc_comment
    if not doc or ctx.after ~= "" then
      return
    end
    local opened = vim
      .iter(doc.open)
      :any(function(open) return ctx.before:match("^%s*" .. vim.pesc(open) .. "$") ~= nil end)
    if not opened or vim.startswith(vim.trim(next_code_line(ctx)), vim.trim(doc.leader)) then
      return
    end
    if not continues_comments(doc.leader) then
      return keycodes.CR .. doc.close .. keycodes.OPEN_ABOVE .. doc.leader
    end
    -- The leader of a line left empty loses its trailing space, so the
    -- closing line is written first and the middle one opened above it
    return keycodes.CR .. doc.close:sub(-1) .. keycodes.OPEN_ABOVE
  end,
}

--- The shared <CR> handlers, in the order they are asked.
---@type twain.Handler[]
M.builtin = {
  require("twain.handlers.tags").split_tag,
  split_string,
  close_block,
  close_doc_comment,
}

return M
