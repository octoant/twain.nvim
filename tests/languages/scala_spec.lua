filetype("scala")
case('""" multi-line string', {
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
  parser = "scala",
})
