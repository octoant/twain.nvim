-- What every language shares, typed in Lua.
filetype("lua")

-- brackets
case("( pairs", {
  before = "‸",
  keys = "(",
  after = "(‸)",
})
case("[ pairs", {
  before = "‸",
  keys = "[",
  after = "[‸]",
})
case("{ pairs", {
  before = "‸",
  keys = "{",
  after = "{‸}",
})
case("type inside, step over", {
  before = "‸",
  keys = "f(x);",
  after = "f(x);‸",
})
case("nested", {
  before = "‸",
  keys = "f(g(x));",
  after = "f(g(x));‸",
})
case("a ) typed by hand is not swallowed", {
  before = "‸)",
  keys = ")",
  after = ")‸)",
})
case("no pair before a word", {
  before = "‸foo",
  keys = "(",
  after = "(‸foo",
})
case("escaped", {
  before = "‸",
  keys = "\\(",
  after = "\\(‸",
})
case("balance: a ) waiting on the line", {
  before = "x = ‸b)",
  keys = "(",
  after = "x = (‸b)",
})
case("balance ignores ) in a string", {
  before = 'print(‸ ")")',
  keys = "(",
  after = 'print((‸) ")")',
})

-- quotes
case('" pairs and steps over', {
  before = "‸",
  keys = '"ab"x',
  after = '"ab"x‸',
})
case("apostrophe in a string", {
  before = "‸",
  keys = "\"it's",
  after = '"it\'s‸"',
})
case("apostrophe in a comment", {
  before = "-- ‸",
  keys = "don't",
  after = "-- don't‸",
})
case("quote after a word", {
  before = "‸",
  keys = "x'",
  after = "x'‸",
})

-- <BS>, <CR>, <Space>
case("<BS> deletes the pair", {
  before = "‸",
  keys = "(<BS>",
  after = "‸",
})
case("<CR> splits the pair", {
  before = [[
    local t = ‸
  ]],
  keys = "{<CR>a = 1",
  after = [[
    local t = {
      a = 1‸
    }
  ]],
})
case("fly: } jumps to the one below", {
  before = [[
    local t = ‸
  ]],
  keys = "{<CR>a = 1}x",
  after = [[
    local t = {
      a = 1
    }x‸
  ]],
})
case("<Space> pads", {
  before = "‸",
  keys = "f( ",
  after = "f( ‸ )",
})
case("<Space>: type, then step over", {
  before = "‸",
  keys = "f( x);",
  after = "f( x );‸",
})
case("<Space>: <BS> removes both", {
  before = "‸",
  keys = "f( <BS>x",
  after = "f(x‸)",
})
case("<Space> outside a pair", {
  before = "‸",
  keys = "a b",
  after = "a b‸",
})

-- brace matching across lines
case("block: ) below waits", {
  before = [[
    if x then
      foo‸
        a, b)
    end
  ]],
  keys = "(",
  after = [[
    if x then
      foo(‸
        a, b)
    end
  ]],
})
case("block: balanced below pairs", {
  before = [[
    if x then
      foo‸
      bar(a, b)
    end
  ]],
  keys = "(",
  after = [[
    if x then
      foo(‸)
      bar(a, b)
    end
  ]],
})
case("block: inside an open call pairs", {
  before = [[
    foo(
      ‸
    )
  ]],
  keys = "(",
  after = [[
    foo(
      (‸)
    )
  ]],
})
case("block: ) in a string below is ignored", {
  before = [[
    local a‸
    local s = ")"
  ]],
  keys = "(",
  after = [[
    local a(‸)
    local s = ")"
  ]],
})
case("block: ) in a comment below is ignored", {
  before = [[
    local a‸
    -- see b)
  ]],
  keys = "(",
  after = [[
    local a(‸)
    -- see b)
  ]],
})
case("block: { waits for } below", {
  before = [[
    local t = ‸
    a = 1 }
  ]],
  keys = "{",
  after = [[
    local t = {‸
    a = 1 }
  ]],
})

-- fast wrap
case("wrap a call chain", {
  before = "‸foo.bar(x), y",
  keys = "(<M-e>",
  after = "(‸foo.bar(x)), y",
})
case("wrap a Cyrillic identifier", {
  before = "‸привет, y",
  keys = "(<M-e>",
  after = "(‸привет), y",
})
case("wrap a mixed Unicode call chain", {
  before = "‸café.名字(x), y",
  keys = "(<M-e>",
  after = "(‸café.名字(x)), y",
})
case("wrap a multibyte operator without splitting it", {
  before = "‸→ y",
  keys = "(<M-e>",
  after = "(‸→) y",
})
case("wrap a string", {
  before = '‸"abc" + 1',
  keys = "(<M-e>",
  after = '(‸"abc") + 1',
})
case("wrap moves a padded closer", {
  before = "‸ foo, y",
  keys = "(<M-e>",
  after = "(‸ foo), y",
})
case("wrap, then step over", {
  before = "‸foo, y",
  keys = "(<M-e>x<Right><Right><Right>)z",
  after = "(xfoo)z‸, y",
})
case("wrap with nothing to wrap", {
  before = "‸",
  keys = "a<M-e>",
  after = "a‸",
})

-- without a parser the text decides
case("no parser: an odd quote closes", {
  before = 'x = "ab‸',
  keys = '"',
  after = 'x = "ab"‸',
  filetype = "conf",
})

-- abbreviations still expand on a mapped <Space> and <CR>
vim.cmd("iabbrev teh the")
case("abbreviation on <Space>", {
  before = "‸",
  keys = "teh x",
  after = "the x‸",
})
case("abbreviation on <CR>", {
  before = [[‸]],
  keys = "teh<CR>x",
  after = [[
    the
    x‸
  ]],
})

-- a quote after a backslash: escaped after an odd number of them
case("an escaped quote is typed as is", {
  before = [["\‸"]],
  keys = '"',
  after = [["\"‸"]],
})
case("a quote after an escaped backslash steps over", {
  before = [["a\\‸"]],
  keys = '"',
  after = [["a\\"‸]],
})
case([[typing "\" types an escaped quote]], {
  before = [[‸]],
  keys = [["\"]],
  after = [["\"‸"]],
})
