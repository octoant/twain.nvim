--- Julia.
---
--- * `""` + `"` opens a triple-quoted string: `"""‸"""`. Only `"`:
---   `'` is a character literal and also the adjoint operator (`A'`).

---@type twain.Language
local julia = {
  triple_quotes = { '"' },
}

return julia
