--- Swift.
---
--- * `<` pairs where it opens generic arguments: after a capitalized name
---   (`Array<`, `Result<`). After a lowercase name it stays a comparison.
--- * `""` + `"` opens a multi-line string: `"""‸"""`.

---@type twain.Language
local swift = {
  pairs = { ["<"] = ">" },
  triple_quotes = { '"' },
  rules = {
    generics = { char = "<", after = { "%f[%w_]%u[%w_]*$", "::[%w_]*$" } },  -- `List<`, `std::vector<`
  },
}

return swift
