--- Scala. Type parameters use `[...]`, which pairs like any bracket.
---
--- * `""` + `"` opens a multi-line string: `"""‸"""`.
--- * <CR> inside a `"` string splits it, joined with `+`; `'` is a char.
--- * <CR> after `/**` or `/*` adds the closing ` */`.

---@type twain.Language
local scala = {
  triple_quotes = { '"' },
  string_concat = { operator = "+", quotes = { '"' } },
  doc_comment = { open = { "/**", "/*" }, leader = " * ", close = " */" },
}

return scala
