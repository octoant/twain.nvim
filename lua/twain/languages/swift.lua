--- Swift.
---
--- * `<` pairs where it opens generic arguments: after a capitalized name
---   (`Array<`, `Result<`). After a lowercase name it stays a comparison.

---@type twain.Language
local swift = {
  pairs = { ["<"] = ">" },
  rules = {
    generics = { char = "<", after = { "%f[%w_]%u[%w_]*$", "::[%w_]*$" } },  -- `List<`, `std::vector<`
  },
}

return swift
