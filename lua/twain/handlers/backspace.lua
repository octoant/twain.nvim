--- The <BS> handlers every language has. What twain typed at once, <BS>
--- deletes at once while it is still empty:
---   * `blocks`: `{% ‸ %}` + <BS> gives `‸` (Jinja), `<%‸ %>` (ERB);
---   * `triple_quotes`: `"""‸"""` + <BS> gives `‸` (Python, Julia, ...).
--- Each handler is shared code that acts only where the language has the
--- data it needs (`language.blocks`, `language.triple_quotes`), so adding a
--- block to a language is enough for <BS> to know it.
---
--- Order of the `backspace` phase: handlers added with `add_handler`, then
--- the language's own (`language.backspace`), then these. When none takes
--- the key, the shared behavior runs: a pair around the cursor is deleted
--- whole, or one character as usual.
local keycodes = require("twain.keycodes")

local M = {}

--- Keys deleting `open` before the cursor and `close` after it: one <BS>
--- per character of `open` and one <Del> per character of `close`, counted
--- in characters, not bytes, since <BS> deletes a character.
---@param open string
---@param close string
---@return string
local function delete_around(open, close)
  return keycodes.BS:rep(vim.str_utfindex(open, "utf-32")) .. keycodes.DEL:rep(vim.str_utfindex(close, "utf-32"))
end

--- The shared <BS> handlers, in the order they are asked.
---@type twain.Handler[]
M.builtin = {
  {
    -- `{% ‸ %}` + <BS> gives `‸`: the cursor sits right between the opener
    -- and the closer of one of the language's blocks, padding included
    name = "blocks",
    handle = function(ctx)
      for _, block in ipairs(ctx.language.blocks or {}) do
        if vim.endswith(ctx.before, block.open) and vim.startswith(ctx.after, block.close) then
          return delete_around(block.open, block.close)
        end
      end
    end,
  },
  {
    -- `"""‸"""` + <BS> gives `‸` where the language has triple-quoted
    -- strings: three quotes on each side of the cursor
    name = "triple_quotes",
    handle = function(ctx)
      for _, quote in ipairs(ctx.language.triple_quotes or {}) do
        local triple = quote:rep(3)
        if vim.endswith(ctx.before, triple) and vim.startswith(ctx.after, triple) then
          return delete_around(triple, triple)
        end
      end
    end,
  },
}

return M
