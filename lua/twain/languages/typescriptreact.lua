--- TSX: TypeScript (everything in `typescript.lua`) plus tags.
---
--- * `>` that ends an opening tag adds the closing tag, as in HTML, with the
---   same void elements. Component names count (`<Foo.Bar>`), and so do
---   attributes holding expressions.
--- * `<>` gets `</>` (fragments).
--- * `<` right after a word or `)` is not a tag but type arguments:
---   `useState<T>()`, `f<T>(x)`. Generics still pair there.
--- * <CR> between two tags splits them, with the indent fixed.

---@type twain.Language
local typescriptreact = vim.tbl_deep_extend("force", vim.deepcopy(require("twain.languages.typescript")), {
  tags = {
    void = vim.deepcopy(require("twain.languages.html").tags.void),
    fragments = true,    -- `<>` gets `</>`
    after_word = false,  -- `f<T>`, `a<b>c` are not tags
  },
})

return typescriptreact
