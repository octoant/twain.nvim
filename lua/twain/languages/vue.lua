--- Vue single-file components.
---
--- * Tags close as in HTML, with the same void elements and comments.
--- * `<script>` and `<style>` blocks are embedded languages: with a
---   treesitter parser, the JavaScript, TypeScript or CSS rules apply inside
---   them when those languages are listed.
--- `{{ }}` needs nothing: `{` pairs twice.

---@type twain.Language
local vue = {
  tags = vim.deepcopy(require("twain.languages.html").tags),
}

return vue
