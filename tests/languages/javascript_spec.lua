filetype("javascript")
case("tagged template", {
  before = "‸",
  keys = "html`",
  after = "html`‸`",
})
case("no < pair", {
  before = "a ‸",
  keys = "<",
  after = "a <‸",
})
case("no tags", {
  before = "‸",
  keys = "<div>",
  after = "<div>‸",
})
case("/** closes */", {
  before = "‸",
  keys = "/**<CR>x",
  after = [[
    /**
     * x‸
     */
  ]],
})
case("<CR> splits a string with +", {
  before = [[
    const s = 'abc‸def';
  ]],
  keys = "<CR>",
  after = [[
    const s = 'abc' +
    '‸def';
  ]],
  parser = "javascript",
})
