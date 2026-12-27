--- Groovy.
---
--- * `""` + `"` and `''` + `'` open triple-quoted strings.
--- * <CR> inside a string (`"` or `'`) splits it, joined with `+`.
--- * <CR> after `/**` or `/*` adds the closing ` */`.

---@type twain.Language
local groovy = {
  triple_quotes = { '"', "'" },
  string_concat = { operator = "+" },
  doc_comment = { open = { "/**", "/*" }, leader = " * ", close = " */" },
}

return groovy
