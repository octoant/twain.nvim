--- Prose: plain text, commit messages, reStructuredText, Org, Neorg, mail.
--- Not a filetype of its own: listing "prose" turns on every filetype in
--- `filetypes`.
---
--- * `'` never pairs: in prose it is an apostrophe (`don't`) or a closing
---   quotation mark. Brackets and `"` pair as usual.

---@type twain.Language
local prose = {
  filetypes = { "text", "gitcommit", "rst", "org", "norg", "mail" },  -- also turned on by listing "prose"
  rules = {
    prose_apostrophe = { char = "'", after = {} },  -- `'` never starts a string in prose
  },
}

return prose
