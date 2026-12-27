filetype("elixir")
case("already closed: no end", {
  before = [[
    def f do‸
    end
  ]],
  keys = "<CR>y",
  after = [[
    def f do
    y‸
    end
  ]],
})
case('""" opens a block', {
  before = "‸",
  keys = '"""',
  after = '"""‸"""',
})
case("''' is not a block", {
  before = "‸",
  keys = "'''",
  after = "'''‸'",
})
