--- Pairs on the `:` command line, decided by the same rules as in buffers,
--- on plain text: no syntax, no language, and no handlers.
---
--- What it does: brackets and quotes pair, a closer right after the cursor
--- is stepped over, <BS> between a pair deletes both halves. It is simpler
--- than Insert mode on purpose: no tracking (a command line is short and
--- seen whole), no blocks, no <CR> (which runs the command).
---
--- Only `:` lines. Searches (`/`, `?`) are left alone, where `(` is a regex
--- group more often than a pair, and so are `input()` prompts. Turned off
--- with the name `cmdline`, or with `vim.g.twain = false`. `languages`
--- does not matter here: the command line has no filetype.
local config = require("twain.config")
local delimiters = require("twain.delimiters")
local context = require("twain.context")
local engine = require("twain.engine")
local keycodes = require("twain.keycodes")

local M = {}

--- The brackets, and the quotes of Vim script (a backtick is rare there).
local PAIRS = vim.tbl_extend("error", delimiters.BRACKETS, { ['"'] = '"', ["'"] = "'" })

--- Whether twain works on the command line now: a `:` line, `cmdline`
--- not disabled, and twain not turned off everywhere.
---@return boolean
local function active()
  return vim.fn.getcmdtype() == ":" and config.is_on("cmdline") and vim.g.twain ~= false
end

--- An opening character or quote typed on the command line: steps over the
--- same quote, or pairs when the rules allow.
---@param open string
---@param close string
---@return string keys
local function on_open(open, close)
  if not active() then
    return open
  end
  local ctx = context.cmdline(open .. close)
  if ctx.kind == "quote" and ctx.next == close and ctx.prev ~= "\\" then
    return keycodes.cmdline.RIGHT
  end
  return engine.decide(ctx) and open .. close .. keycodes.cmdline.LEFT or open
end

--- A closing bracket typed on the command line: steps over the same one
--- right after the cursor. Without tracking, any such closer is stepped
--- over, as is usual on a command line.
---@param close string
---@return string keys
local function on_close(close)
  if active() and context.cmdline("").next == close then
    return keycodes.cmdline.RIGHT
  end
  return close
end

--- <BS> on the command line: deletes both halves of a pair around the
--- cursor. On an empty line <BS> still leaves the command line, as usual.
---@return string keys
local function on_bs()
  local ctx = context.cmdline("")
  if active() and ctx.next ~= "" and PAIRS[ctx.prev] == ctx.next then
    return keycodes.BS .. keycodes.DEL
  end
  return keycodes.BS
end

--- A Command-line mode expression mapping (keys already converted).
---@param lhs string
---@param rhs fun(): string
---@param desc string
local function map(lhs, rhs, desc) vim.keymap.set("c", lhs, rhs, { expr = true, replace_keycodes = false, desc = desc }) end

--- Maps the brackets and quotes on the command line, and <BS> when nothing
--- else maps it there. The mappings decide on every press whether to act
--- (`active`), so `disable` and `vim.g.twain` work without unmapping.
function M.setup()
  for open, close in pairs(PAIRS) do
    map(open, function() return on_open(open, close) end, "Auto-pair " .. open .. close)
    if open ~= close then
      map(close, function() return on_close(close) end, "Step over " .. close)
    end
  end
  if vim.fn.maparg("<BS>", "c") == "" then
    map("<BS>", on_bs, "Delete auto-pair")
  end
end

return M
