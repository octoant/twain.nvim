--- Markdown.
---
--- * `'` never pairs: in prose it is an apostrophe (`don't`) or a closing
---   quotation mark.

---@type twain.Language
local markdown = {
  rules = {
    prose_apostrophe = { char = "'", after = {} },  -- `'` never starts a string in prose
  },
}

return markdown
