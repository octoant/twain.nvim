--- C++. Turned on by listing "cpp"; also covers Objective-C++ (`objcpp`).
---
--- * `<` pairs after `#include` (always) and where it opens template
---   arguments: after a capitalized name (`Map<`) or a qualified name
---   (`std::vector<`). After a lowercase name it stays a comparison
---   (`i < n`), since nothing on the line tells `vec<` from `i<`.
--- * Literals may carry an encoding or raw prefix (`u8"`, `R"`, `LR"`), so
---   a quote right after one pairs.
--- * <CR> inside a string splits it into two adjacent literals, but not in a
---   raw string (`R"(...)"`): there the split would end up in the text.
--- * <CR> after `/**` or `/*` adds the closing ` */`.

---@type twain.Language
local cpp = {
  filetypes = { "objcpp" },  -- also turned on by listing "cpp"
  pairs = { ["<"] = ">" },
  raw_string_prefixes = { "R", "u8R", "uR", "UR", "LR" },  -- <CR> does not split `R"(...)"`
  string_prefixes = {
    ['"'] = { "R", "u8", "u", "U", "L", "u8R", "uR", "UR", "LR" },
    ["'"] = { "u8", "u", "U", "L" },
  },
  rules = {
    include = { char = "<", always_after = { "^%s*#%s*include%s*$" } },      -- `#include <`
    generics = { char = "<", after = { "%f[%w_]%u[%w_]*$", "::[%w_]*$" } },  -- `List<`, `std::vector<`
  },
  string_concat = { operator = "", quotes = { '"' } },
  doc_comment = { open = { "/**", "/*" }, leader = " * ", close = " */" },
}

return cpp
