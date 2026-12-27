filetype("groovy")
case('""" multi-line string', {
  before = "‸",
  keys = '"""',
  after = '"""‸"""',
})
case("''' multi-line string", {
  before = "‸",
  keys = "'''",
  after = "'''‸'''",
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
    def s = 'abc‸def'
  ]],
  keys = "<CR>",
  after = [[
    def s = 'abc' +
    '‸def'
  ]],
  parser = "groovy",
})
