--- Rust.
---
--- * `<` pairs where it opens type arguments: after a capitalized name
---   (`Vec<`, `Option<`) or a path (`collect::<`). After a lowercase name it
---   stays a comparison.
--- * `|` pairs where closure parameters start: at the start of a line, after
---   `(`, `,`, `=`, `{`, `:`, `move` or `return`. Elsewhere it is the `|`
---   operator.
--- * `'` after `&` or `<` starts a lifetime (`&'a`, `<'a>`), not a char.
--- * A quote right after a string prefix pairs: `r"`, `b"`, `br"`, `c"`,
---   `b'`.

---@type twain.Language
local rust = {
  pairs = {
    ["<"] = ">",
    ["|"] = "|",
  },
  string_prefixes = {
    ['"'] = { "r", "b", "br", "c", "cr" },
    ["'"] = { "b" },
  },
  rules = {
    lifetime = { char = "'", not_after = { "[&<]$" } }, -- `&'a`, `<'a>`
    generics = { char = "<", after = { "%f[%w_]%u[%w_]*$", "::[%w_]*$" } }, -- `List<`, `std::vector<`
    closures = { -- `|` where a closure may start; elsewhere an operator (`a | b`)
      char = "|",
      after = {
        "^%s*$",
        "[%(,={:]%s*$",
        "%f[%w_]do%s*$",
        "%f[%w_]move%s*$",
        "%f[%w_]return%s*$",
      },
    },
  },
}

return rust
