--- Embedded Ruby (ERB templates).
---
--- * `<` + `%` gives `<%‸ %>`: the cursor sits right after `<%`, where `=`
---   (output) or `#` (comment) usually follows, so no padding before it.
--- * <BS> in an empty `<%‸ %>` deletes all of it.

---@type twain.Language
local eruby = {
  blocks = {
    { open = "<%", close = " %>" },
  },
}

return eruby
