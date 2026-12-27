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
-- <CR> in a string splits it with ..
case('<CR> splits a "string"', {
  before = [[
    x = "abc‸def"
  ]],
  keys = "<CR>y",
  after = [[
    x = "abc" ..
    "y‸def"
  ]],
})
case("<CR> splits a 'string'", {
  before = [[
    x = 'abc‸def'
  ]],
  keys = "<CR>",
  after = [[
    x = 'abc' ..
    '‸def'
  ]],
})
case("<CR> after a closed string is plain", {
  before = [[
    x = "abc"‸
  ]],
  keys = "<CR>y",
  after = [[
    x = "abc"
    y‸
  ]],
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
-- <CR> after a line that opens a block adds its end
case("then adds end", {
  before = [[
    if x then‸
  ]],
  keys = "<CR>y()",
  after = [[
    if x then
      y()‸
    end
  ]],
})
case("do adds end", {
  before = [[
    for i = 1, 2 do‸
  ]],
  keys = "<CR>y()",
  after = [[
    for i = 1, 2 do
      y()‸
    end
  ]],
})
case("function adds end", {
  before = [[
    local function f(a)‸
  ]],
  keys = "<CR>y()",
  after = [[
    local function f(a)
      y()‸
    end
  ]],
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
case("inner block, outer end below", {
  before = [[
    if a then
      for i = 1, 2 do‸
    end
  ]],
  keys = "<CR>y()",
  after = [[
    if a then
      for i = 1, 2 do
        y()‸
      end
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
