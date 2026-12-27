--- TypeScript. Turned on by listing "typescript"; also covers TSX
--- (`typescriptreact`), which adds tags (see `typescriptreact.lua`).
---
--- * `<` pairs where it opens type arguments: after a capitalized name
---   (`Array<`, `Promise<`). After a lowercase name it stays a comparison.
--- * A backtick right after any identifier starts a tagged template
---   (`` sql`...` ``), so it pairs.
--- * <CR> inside a string (`"` or `'`) splits it, joined with `+`.
--- * <CR> after `/**` or `/*` adds the closing ` */`.

---@type twain.Language
local typescript = {
  filetypes = { "typescriptreact" },  -- also turned on by listing "typescript"
  pairs = { ["<"] = ">" },
  string_prefixes = { ["`"] = "*" },
  rules = {
    generics = { char = "<", after = { "%f[%w_]%u[%w_]*$", "::[%w_]*$" } },  -- `List<`, `std::vector<`
  },
  string_concat = { operator = "+" },
  doc_comment = { open = { "/**", "/*" }, leader = " * ", close = " */" },
}

return typescript
