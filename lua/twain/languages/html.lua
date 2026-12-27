--- HTML.
---
--- * `>` that ends an opening tag adds the closing tag:
---   `<div class="a"` + `>` gives `<div class="a">‸</div>`. Not for void
---   elements, which never have one (`<br>`, `<img>`), not for self-closing
---   tags (`<x />`), and not inside a comment.
--- * <CR> between the two tags puts the closing one on its own line.
--- * Without a treesitter parser, comments are recognized by `<!--` and
---   `-->` on the cursor line.
--- Vue, JSX and TSX reuse the list of void elements from here.

---@type twain.Language
local html = {
  tags = {
    -- elements that have no closing tag
    void = {
      "area",
      "base",
      "br",
      "col",
      "embed",
      "hr",
      "img",
      "input",
      "link",
      "meta",
      "param",
      "source",
      "track",
      "wbr",
    },
    comment = { "<!--", "-->" },
  },
}

return html
