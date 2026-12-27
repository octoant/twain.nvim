filetype("java")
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
case('""" text block', {
  before = "‸",
  keys = '"""',
  after = '"""‸"""',
})
case("<CR> splits a string with +", {
  before = [[
    String s = "abc‸def";
  ]],
  keys = "<CR>",
  after = [[
    String s = "abc" +
    "‸def";
  ]],
  parser = "java",
})
case("<CR> in a char: no split", {
  before = [[
    char c = 'a‸';
  ]],
  keys = "<CR>",
  after = [[
    char c = 'a
    ‸';
  ]],
  parser = "java",
})
case("wrap moves a > after the cursor", {
  before = "x = ‸>y",
  keys = "<M-e>",
  after = "x = ‸y>",
})
