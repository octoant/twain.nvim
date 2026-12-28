--- The handlers of an opening character every language has. Each types a
--- whole construct at once, with the cursor inside it:
---   * `close_tag` (`tags`): `<div>` gets `</div>`;
---   * `blocks` (`blocks`): `{%` gives `{% ‸ %}`;
---   * `fence` (`fences`): ``` at the start of a line opens a fenced block;
---   * `triple_quotes` (`triple_quotes`): `""` + `"` gives `"""‸"""`.
--- Each is shared code that acts only where the language has the data it
--- needs, and reads its values from there.
---
--- Order of the `open` phase: handlers added with `add_handler`, then the
--- language's own (`language.open`), then these. When none takes the key,
--- the rules decide whether the character pairs.
---
--- Some of these are about characters that pair nothing (`%`, `>`): those
--- are mapped as the language's triggers (`M.triggers`).
local delimiters = require("twain.delimiters")
local keycodes = require("twain.keycodes")

local M = {}

--- The keys that open a block, or nil when the character typed does not
--- complete its opener.
---
--- `{` + `%` gives `{% ‸ %}` for the block `{ open = "{% ", close = " %}" }`:
--- the last character of the opener (without padding), typed right after
--- the rest of it. The padding of `open` goes after the typed character,
--- then `close`, and the cursor moves back in between.
---
--- When the opener starts with a bracket, typing it already paired it
--- (`{‸}`). That closing bracket is reused as the end of the closer rather
--- than doubled: `{‸}` + `%` gives `{% ‸ %}`, not `{% ‸ %}}`.
---@param ctx twain.Context
---@param block twain.Block
---@return string? keys
local function open_block(ctx, block)
  local opener = vim.trim(block.open)
  if ctx.open ~= opener:sub(-1) or not vim.endswith(ctx.before, opener:sub(1, -2)) then
    return
  end
  local close = block.close
  if ctx.next == close:sub(-1) and delimiters.BRACKETS[opener:sub(1, 1)] == ctx.next then
    close = close:sub(1, -2)
  end
  local padding = block.open:sub(#opener + 1)
  return ctx.open .. padding .. close .. keycodes.left(#close)
end

--- The characters that end a block opener or a tag: typing them runs the
--- open handlers, though they pair nothing (`%` in `{%`, `>` of a tag).
--- `twain.languages` adds them to the language's `triggers` when it
--- resolves the language, and `twain.insert` maps them in its buffers.
---@param language twain.Language
---@return string[]
function M.triggers(language)
  local chars = {}
  for _, block in ipairs(language.blocks or {}) do
    chars[vim.trim(block.open):sub(-1)] = true
  end
  if language.tags then
    chars[">"] = true
  end
  return vim.tbl_keys(chars)
end

--- The shared handlers of the open phase, in the order they are asked.
---@type twain.Handler[]
M.builtin = {
  require("twain.handlers.tags").close_tag,
  {
    name = "blocks",
    handle = function(ctx)
      for _, block in ipairs(ctx.language.blocks or {}) do
        local keys = open_block(ctx, block)
        if keys then
          return keys
        end
      end
    end,
  },
  {
    -- The last character of a fence at the start of a line opens a fenced
    -- block: the closing fence goes on the line below, and the cursor stays
    -- after the opening one, where the info string (`lua`) goes. Only at
    -- the end of a line, so a fence typed before text is left alone.
    name = "fence",
    handle = function(ctx)
      for _, fence in ipairs(ctx.language.fences or {}) do
        local opened = ctx.open == fence:sub(-1) and ctx.before:match("^%s*" .. vim.pesc(fence:sub(1, -2)) .. "$")
        if opened and ctx.after == "" then
          return ctx.open .. keycodes.CR .. fence .. keycodes.UP_END
        end
      end
    end,
  },
  {
    -- `""` + `"` gives `"""‸"""` where the language has triple-quoted
    -- strings. Only right after exactly two quotes (not a fourth one), and
    -- not before another quote, where the user is closing a string
    name = "triple_quotes",
    handle = function(ctx)
      local quotes = ctx.language.triple_quotes
      if ctx.kind ~= "quote" or not (quotes and vim.tbl_contains(quotes, ctx.open)) then
        return
      end
      local q = ctx.open
      if ctx.before:sub(-2) == q .. q and ctx.before:sub(-3, -3) ~= q and ctx.next ~= q then
        return q .. q:rep(3) .. keycodes.left(3)
      end
    end,
  },
}

return M
