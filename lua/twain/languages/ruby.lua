--- Ruby.
---
--- * `|` pairs where block parameters start: after `do` or `{`
---   (`each do |x|`, `map { |x| }`), at the start of a line, or after `(`,
---   `,`, `=`, `:`. Elsewhere it is the `|` operator (`a | b`).

---@type twain.Language
local ruby = {
  pairs = { ["|"] = "|" },
  rules = {
    closures = {  -- `|` where a closure may start; elsewhere an operator (`a | b`)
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

return ruby
