--- Ruby.
---
--- * `|` pairs where block parameters start: after `do` or `{`
---   (`each do |x|`, `map { |x| }`), at the start of a line, or after `(`,
---   `,`, `=`, `:`. Elsewhere it is the `|` operator (`a | b`).
--- * <CR> after a line that opens a block adds the `end` below, unless the
---   block is already closed there. Keywords count only at the start of a
---   line (`def`, `class`, `if`, ...), since `x if y` is a modifier with no
---   `end`; `do` and `do |x|` count at the end of any line. A line that ends
---   with `end` already (`def f; end`) adds nothing.

---@type twain.Language
local ruby = {
  pairs = { ["|"] = "|" },
  rules = {
    -- `|` where a closure may start; elsewhere an operator (`a | b`)
    closures = {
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
  -- `end` after a line that opens a block; a keyword counts only at
  -- the start of the line (`x if y` is a modifier)
  block_end = {
    text = "end",
    after = {
      "^%s*def%f[^%w_]",
      "^%s*class%f[^%w_]",
      "^%s*module%f[^%w_]",
      "^%s*if%f[^%w_]",
      "^%s*unless%f[^%w_]",
      "^%s*while%f[^%w_]",
      "^%s*until%f[^%w_]",
      "^%s*case%f[^%w_]",
      "^%s*begin%f[^%w_]",
      "^%s*for%f[^%w_]",
      "%f[%w_]do$",
      "%f[%w_]do%s*|[^|]*|$",
    },
    not_after = { "%f[%w_]end$" },
  },
}

return ruby
