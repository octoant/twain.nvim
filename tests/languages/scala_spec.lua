filetype("scala")
case('""" multi-line string', {
  before = "‸",
  keys = '"""',
  after = '"""‸"""',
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
    val s = "abc‸def"
  ]],
  keys = "<CR>",
  after = [[
    val s = "abc" +
    "‸def"
  ]],
  parser = "scala",
})
