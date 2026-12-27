filetype("c")
case("#include <", {
  before = "‸",
  keys = "#include <stdio.h",
  after = "#include <stdio.h‸>",
})
case("< elsewhere: no pair", {
  before = "‸",
  keys = "if (a <",
  after = "if (a <‸)",
})
case("A <: no pair", {
  before = "‸",
  keys = "A <",
  after = "A <‸",
})
case("u8 string prefix", {
  before = "‸",
  keys = 'u8"',
  after = 'u8"‸"',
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
})
case("/** already closed", {
  before = [[
    /**‸
     */
  ]],
  keys = "<CR>x",
  after = [[
    /**
     * x‸
     */
  ]],
})
