filetype("ruby")
case("block parameters", {
  before = "each do ‸",
  keys = "|",
  after = "each do |‸|",
})
case("block parameters in braces", {
  before = "each { ‸ }",
  keys = "|x|",
  after = "each { |x|‸ }",
})
case("or: no pair", {
  before = "a ‸",
  keys = "|",
  after = "a |‸",
})
case("def adds end", {
  before = "def f(a)‸",
  keys = "<CR>y",
  after = [[
    def f(a)
      y‸
    end
  ]],
})
case("class adds end", {
  before = "class A‸",
  keys = "<CR>y",
  after = [[
    class A
      y‸
    end
  ]],
})
case("do |x| adds end", {
  before = "xs.each do |x|‸",
  keys = "<CR>y",
  after = [[
    xs.each do |x|
      y‸
    end
  ]],
})
case("modifier if: no end", {
  before = [[
    y if x‸
  ]],
  keys = "<CR>z",
  after = [[
    y if x
    z‸
  ]],
})
case("a line ending in end: no end", {
  before = [[
    def f; end‸
  ]],
  keys = "<CR>z",
  after = [[
    def f; end
    z‸
  ]],
})
