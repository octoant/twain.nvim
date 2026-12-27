--- JavaScript. Turned on by listing "javascript"; also covers JSX
--- (`javascriptreact`), which adds tags (see `javascriptreact.lua`).
---
--- * A backtick right after any identifier starts a tagged template
---   (`` html`...` ``), so it pairs.
--- * <CR> inside a string (`"` or `'`) splits it, joined with `+`.
--- * <CR> after `/**` or `/*` adds the closing ` */`.

---@type twain.Language
local javascript = {
  filetypes = { "javascriptreact" }, -- also turned on by listing "javascript"
  string_prefixes = { ["`"] = "*" },
  string_concat = { operator = "+" },
  doc_comment = { open = { "/**", "/*" }, leader = " * ", close = " */" },
}

return javascript
