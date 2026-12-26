filetype("lua")
case("no < pair", {
  before = "‸",
  keys = "A<",
  after = "A<‸",
})
case("| is plain", {
  before = "‸",
  keys = "(|",
  after = "(|‸)",
})
case("<CR> after an escape does not split", {
  before = [[
    x = "ab\\‸def"
  ]],
  keys = "<CR>",
  after = [[
    x = "ab\\
    ‸def"
  ]],
})
case("<CR> in [[ ]] does not split", {
  before = "x = [[abc‸def]]",
  keys = "<CR>",
  after = "x = [[abc\n‸def]]",
})
case("already closed: no end", {
  before = [[
    if x then‸
    end
  ]],
  keys = "<CR>y()",
  after = [[
    if x then
      y()‸
    end
  ]],
})
case("then in a comment: no end", {
  before = [[
    -- and then‸
  ]],
  keys = "<CR>y",
  after = [[
    -- and then
    -- y‸
  ]],
})
case("mid-line: no end", {
  before = [[
    if x then‸ y()
  ]],
  keys = "<CR>",
  after = [[
    if x then
      ‸y()
  ]],
})
case("wrap leaves a > alone", {
  before = "x = ‸>y",
  keys = "<M-e>",
  after = "x = ‸>y",
})
