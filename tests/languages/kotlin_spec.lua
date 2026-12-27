filetype("kotlin")
case("generics", {
  before = "‸",
  keys = "List<",
  after = "List<‸>",
})
case("generics: step over", {
  before = "‸",
  keys = "List<T> x",
  after = "List<T> x‸",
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
case('""" raw string', {
  before = "‸",
  keys = '"""',
  after = '"""‸"""',
})
case("<CR> splits a string with +", {
  before = [[
    val s = "abc‸def"
  ]],
  keys = "<CR>",
  after = [[
    val s = "abc" +
    "‸def"
  ]],
  parser = "kotlin",
})
