--- TeX and LaTeX. Turned on by listing "tex"; also covers plain TeX
--- (`plaintex`).
---
--- * `$` pairs: `$‸$` for inline math.
--- * `'` never pairs: in prose it is an apostrophe or a closing quotation
---   mark (TeX quotes with ``` `` ``` and `''`).

---@type twain.Language
local tex = {
  filetypes = { "plaintex" },  -- also turned on by listing "tex"
  pairs = { ["$"] = "$" },
  rules = {
    prose_apostrophe = { char = "'", after = {} },  -- `'` never starts a string in prose
  },
}

return tex
