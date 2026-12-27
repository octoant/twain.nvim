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
case("<CR> splits a string", {
  before = [[
    char *s = "abc‸def";
  ]],
  keys = "<CR>",
  after = [[
    char *s = "abc"
    "‸def";
  ]],
})
case("<CR> splits a string that was split before", {
  before = [[
    char *s = "ab"
    "cd‸ef";
  ]],
  keys = "<CR>",
  after = [[
    char *s = "ab"
    "cd"
    "‸ef";
  ]],
})
case("<CR> between adjacent strings is plain", {
  before = [[
    char *s = "ab" ‸"cd";
  ]],
  keys = "<CR>",
  after = [[
    char *s = "ab" 
    ‸"cd";
  ]],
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
case("/** closes */", {
  before = "‸",
  keys = "/**<CR>x",
  after = [[
    /**
     * x‸
     */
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
