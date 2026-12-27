filetype("typescript")
case("generics", {
  before = "‸",
  keys = "Array<",
  after = "Array<‸>",
})
case("generics: step over", {
  before = "‸",
  keys = "Array<T> x",
  after = "Array<T> x‸",
})
case("comparison: no pair", {
  before = "a ‸",
  keys = "<",
  after = "a <‸",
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
case("tagged template", {
  before = "‸",
  keys = "html`",
  after = "html`‸`",
})
case("no tags", {
  before = "‸",
  keys = "<div>",
  after = "<div>‸",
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
  parser = "typescript",
})
