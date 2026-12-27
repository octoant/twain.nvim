--- Java.
---
--- * `<` pairs where it opens type arguments: after a capitalized name
---   (`List<`, `Map<`) or a qualified one. After a lowercase name it stays a
---   comparison (`i < n`).
--- * `""` + `"` opens a text block: `"""‸"""`.
--- * <CR> inside a `"` string splits it, joined with `+`; `'` is a char.
--- * <CR> after `/**` or `/*` adds the closing ` */`.

---@type twain.Language
local java = {
  pairs = { ["<"] = ">" },
  triple_quotes = { '"' },
  rules = {
    generics = { char = "<", after = { "%f[%w_]%u[%w_]*$", "::[%w_]*$" } },  -- `List<`, `std::vector<`
  },
  string_concat = { operator = "+", quotes = { '"' } },
  doc_comment = { open = { "/**", "/*" }, leader = " * ", close = " */" },
}

return java
