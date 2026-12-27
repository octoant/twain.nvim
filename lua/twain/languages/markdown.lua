--- Markdown.
---
--- * `'` never pairs: in prose it is an apostrophe (`don't`) or a closing
---   quotation mark.
--- * The third backtick at the start of a line opens a fenced code block,
---   with the closing fence below and the cursor where the language name
---   goes. Code inside a fenced block follows its own language when that
---   language is listed and has a treesitter parser.

---@type twain.Language
local markdown = {
  rules = {
    prose_apostrophe = { char = "'", after = {} },  -- `'` never starts a string in prose
  },
  fences = { "```" },  -- the third backtick at the start of a line opens a fenced block
}

return markdown
