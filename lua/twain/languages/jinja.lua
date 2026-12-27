--- Jinja and its family: Django templates (`htmldjango`), Twig, Liquid,
--- Nunjucks. Turned on by listing "jinja", which covers all of them.
---
--- * `{` + `%` gives `{% ‸ %}` (statements), `{` + `#` gives `{# ‸ #}`
---   (comments). The `{` had already paired to `{‸}`; its `}` becomes the
---   end of the closer.
--- * <BS> in an empty one deletes all of it.
--- `{{ }}` needs nothing: `{` pairs twice.

---@type twain.Language
local jinja = {
  filetypes = { "jinja2", "htmldjango", "twig", "liquid", "nunjucks" },  -- also turned on by listing "jinja"
  blocks = {
    { open = "{% ", close = " %}" },
    { open = "{# ", close = " #}" },
  },
}

return jinja
