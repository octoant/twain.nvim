--- C. Turned on by listing "c"; also covers Objective-C (`objc`).
---
--- * `<` pairs only right after `#include`, where it opens a header name
---   (`#include <stdio.h>`); everywhere else it is a comparison or a shift.
--- * Character and string literals may carry an encoding prefix (`u8"`,
---   `L'`), so a quote right after one starts a literal and pairs.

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
}

return c
