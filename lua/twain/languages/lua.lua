--- Lua.
---
--- * <CR> inside a string (`"` or `'`) splits it, joined with `..`:
---   `"ab‸cd"` gives `"ab" ..` / `"cd"`. Long strings (`[[...]]`) are left
---   alone.
--- * <CR> after a line that ends with `then`, `do` or a function header
---   (`function M.f(a, b)`, `local x = function()`) adds the `end` below,
---   unless the block is already closed there.

---@type twain.Language
local lua = {
  string_concat = { operator = ".." },
  block_end = { -- `end` after a line that opens a block
    text = "end",
    after = {
      "%f[%w_]then$",
      "%f[%w_]do$",
      "%f[%w_]function%s*[%w_.:]*%s*%b()$",
    },
  },
}

return lua
