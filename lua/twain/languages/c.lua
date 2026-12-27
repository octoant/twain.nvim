--- C. Turned on by listing "c"; also covers Objective-C (`objc`).
---
--- * `<` pairs only right after `#include`, where it opens a header name
---   (`#include <stdio.h>`); everywhere else it is a comparison or a shift.
--- * Character and string literals may carry an encoding prefix (`u8"`,
---   `L'`), so a quote right after one starts a literal and pairs.
--- * <CR> inside a string splits it into two adjacent literals, which the
---   compiler joins: `"ab‸cd"` gives `"ab"` / `"cd"`. Only `"` strings:
---   `'` is a single character.
--- * <CR> after `/**` or `/*` adds the closing ` */`.

---@type twain.Language
local c = {
  filetypes = { "objc" },  -- also turned on by listing "c"
  pairs = {
    ["<"] = ">"
  },
  string_prefixes = {
    ['"'] = { "u8", "u", "U", "L" },
    ["'"] = { "u8", "u", "U", "L" },
  },
  rules = {
    include = { char = "<", after = { "^%s*#%s*include%s*$" } },  -- `<` only in `#include <`
  },
  string_concat = { operator = "", quotes = { '"' } },
  doc_comment = { open = { "/**", "/*" }, leader = " * ", close = " */" },
}

return c
