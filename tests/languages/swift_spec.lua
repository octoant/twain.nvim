filetype("swift")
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
case('""" multi-line string', {
  before = "‸",
  keys = '"""',
  after = '"""‸"""',
})
case("<CR> splits a string with +", {
  before = [[
    let s = "abc‸def"
  ]],
  keys = "<CR>",
  after = [[
    let s = "abc" +
    "‸def"
  ]],
  parser = "swift",
})
