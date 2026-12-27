--- C++. Turned on by listing "cpp"; also covers Objective-C++ (`objcpp`).
---
--- * `<` pairs after `#include` (always) and where it opens template
---   arguments: after a capitalized name (`Map<`) or a qualified name
---   (`std::vector<`). After a lowercase name it stays a comparison
---   (`i < n`), since nothing on the line tells `vec<` from `i<`.
--- * Literals may carry an encoding or raw prefix (`u8"`, `R"`, `LR"`), so
---   a quote right after one pairs.

---@type twain.Language
local cpp = {
  filetypes = { "objcpp" },  -- also turned on by listing "cpp"
  pairs = { ["<"] = ">" },
  string_prefixes = {
    ['"'] = { "R", "u8", "u", "U", "L", "u8R", "uR", "UR", "LR" },
    ["'"] = { "u8", "u", "U", "L" },
  },
  rules = {
    include = { char = "<", always_after = { "^%s*#%s*include%s*$" } },      -- `#include <`
    generics = { char = "<", after = { "%f[%w_]%u[%w_]*$", "::[%w_]*$" } },  -- `List<`, `std::vector<`
  },
}

return cpp
