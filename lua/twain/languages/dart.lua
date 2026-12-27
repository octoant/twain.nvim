--- Dart.
---
--- * `<` pairs where it opens type arguments: after a capitalized name
---   (`List<`, `Future<`). After a lowercase name it stays a comparison.
--- * <CR> inside a string (`"` or `'`) splits it, joined with `+`.
--- * <CR> after `/**` or `/*` adds the closing ` */`.

---@type twain.Language
local dart = {
  pairs = { ["<"] = ">" },
  rules = {
    generics = { char = "<", after = { "%f[%w_]%u[%w_]*$", "::[%w_]*$" } },  -- `List<`, `std::vector<`
  },
  string_concat = { operator = "+" },
  doc_comment = { open = { "/**", "/*" }, leader = " * ", close = " */" },
}

return dart
