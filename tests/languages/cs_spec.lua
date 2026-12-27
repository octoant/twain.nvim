filetype("cs")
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
case("<CR> splits a string with +", {
  before = [[
    var s = "abc‸def";
  ]],
  keys = "<CR>",
  after = [[
    var s = "abc" +
    "‸def";
  ]],
  parser = "c_sharp",
})
