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
case("modifier if: no end", {
  before =[[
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
