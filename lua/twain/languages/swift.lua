--- Swift.
---
--- * `<` pairs where it opens generic arguments: after a capitalized name
---   (`Array<`, `Result<`). After a lowercase name it stays a comparison.
--- * `""` + `"` opens a multi-line string: `"""‸"""`.
--- * <CR> inside a string splits it, joined with `+`.
--- * <CR> after `/**` or `/*` adds the closing ` */`.

---@type twain.Language
local swift = {
  pairs = { ["<"] = ">" },
  triple_quotes = { '"' },
  rules = {
    generics = { char = "<", after = { "%f[%w_]%u[%w_]*$", "::[%w_]*$" } },  -- `List<`, `std::vector<`
  },
  string_concat = { operator = "+" },
  doc_comment = { open = { "/**", "/*" }, leader = " * ", close = " */" },
}

return swift
