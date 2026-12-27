--- Kotlin.
---
--- * `<` pairs where it opens type arguments: after a capitalized name
---   (`List<`, `Map<`). After a lowercase name it stays a comparison.

---@type twain.Language
local kotlin = {
  pairs = { ["<"] = ">" },
  rules = {
    generics = { char = "<", after = { "%f[%w_]%u[%w_]*$", "::[%w_]*$" } },  -- `List<`, `std::vector<`
  },
}

return kotlin
