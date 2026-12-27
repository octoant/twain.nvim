--- Java.
---
--- * `<` pairs where it opens type arguments: after a capitalized name
---   (`List<`, `Map<`) or a qualified one. After a lowercase name it stays a
---   comparison (`i < n`).

---@type twain.Language
local java = {
  pairs = { ["<"] = ">" },
  rules = {
    generics = { char = "<", after = { "%f[%w_]%u[%w_]*$", "::[%w_]*$" } },  -- `List<`, `std::vector<`
  },
}

return java
