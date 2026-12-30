-- jinja and its family: jinja2, htmldjango, twig, liquid, nunjucks
for _, filetype in ipairs({
  "jinja",
  "jinja2",
  "htmldjango",
  "twig",
  "liquid",
  "nunjucks",
}) do
  case("{% tag", {
    before = "‸",
    keys = "{%x",
    after = "{% x‸ %}",
    filetype = filetype,
  })
  case("{# comment", {
    before = "‸",
    keys = "{#",
    after = "{# ‸ #}",
    filetype = filetype,
  })
end
filetype("jinja")
case("% alone is plain", {
  before = "‸",
  keys = "a%",
  after = "a%‸",
})
case("{{ pairs", {
  before = "‸",
  keys = "{{",
  after = "{{‸}}",
})
case("<BS> deletes an empty tag", {
  before = "‸",
  keys = "{%<BS>x",
  after = "x‸",
})
case("<BS> deletes an empty comment", {
  before = "‸",
  keys = "{#<BS>x",
  after = "x‸",
})
