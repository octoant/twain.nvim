--- The handlers of an opening character every language has. Each types a
--- whole construct at once, with the cursor inside it:
---   * `triple_quotes` (`triple_quotes`): `""` + `"` gives `"""‸"""`.
--- Each is shared code that acts only where the language has the data it
--- needs, and reads its values from there.
---
--- Order of the `open` phase: the language's own (`language.open`), then
--- these. When none takes the key, the rules decide whether the character
--- pairs.
local keycodes = require("twain.keycodes")

local M = {}

--- The shared handlers of the open phase, in the order they are asked.
---@type twain.Handler[]
M.builtin = {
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
