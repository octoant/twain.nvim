--- JSX: JavaScript (everything in `javascript.lua`) plus tags.
---
--- * `>` that ends an opening tag adds the closing tag, as in HTML, with the
---   same void elements. Component names count (`<Foo.Bar>`), and so do
---   attributes holding expressions (`<a onClick={() => x}>`).
--- * `<>` gets `</>` (fragments).
--- * `<` right after a word or `)` is not a tag: `f<T>()`, `a<b>c`.
--- * <CR> between two tags splits them, with the indent fixed.

---@type twain.Language
local javascriptreact = vim.tbl_deep_extend("force", vim.deepcopy(require("twain.languages.javascript")), {
  tags = {
    void = vim.deepcopy(require("twain.languages.html").tags.void),
    fragments = true,    -- `<>` gets `</>`
    after_word = false,  -- `f<T>`, `a<b>c` are not tags
  },
})

return javascriptreact
