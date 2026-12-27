--- Elixir.
---
--- * `""` + `"` opens a heredoc: `"""‸"""`.
--- * <CR> after a line ending in `do` adds the `end` below, unless the block
---   is already closed there.

---@type twain.Language
local elixir = {
  triple_quotes = { '"' },
  block_end = { text = "end", after = { "%f[%w_]do$" } },
}

return elixir
