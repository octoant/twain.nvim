--- C#.
---
--- * `<` pairs where it opens type arguments: after a capitalized name
---   (`List<`, `Dictionary<`) or a qualified one. After a lowercase name it
---   stays a comparison (`i < n`).
--- * <CR> inside a `"` string splits it, joined with `+`.
--- * <CR> after `/**` or `/*` adds the closing ` */`.

---@type twain.Language
local cs = {
  pairs = { ["<"] = ">" },
  rules = {
    generics = { char = "<", after = { "%f[%w_]%u[%w_]*$", "::[%w_]*$" } },  -- `List<`, `std::vector<`
  },
  string_concat = { operator = "+", quotes = { '"' } },
  doc_comment = { open = { "/**", "/*" }, leader = " * ", close = " */" },
}

return cs
