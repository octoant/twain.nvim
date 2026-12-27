--- Python.
---
--- * A quote right after a string prefix pairs: `f"`, `rb'`, `t"` (template
---   strings). After any other identifier a quote is typed alone.
--- * `""` + `"` and `''` + `'` open triple-quoted strings (docstrings).
--- <CR> does not split strings: Python joins adjacent literals only inside
--- brackets, so a split would break a plain assignment.

--- Prefixes that may stand right before either quote.
local PREFIXES = { "f", "r", "b", "u", "rb", "br", "fr", "rf", "t" }

---@type twain.Language
local python = {
  string_prefixes = { ['"'] = PREFIXES, ["'"] = PREFIXES },
  triple_quotes = { '"', "'" },
}

return python
