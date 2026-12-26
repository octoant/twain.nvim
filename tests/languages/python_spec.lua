filetype("python")
case("f-string prefix", {
  before = "‸",
  keys = "f'",
  after = "f'‸'",
})
case("rb prefix", {
  before = "‸",
  keys = 'rb"',
  after = 'rb"‸"',
})
case("other word: no pair", {
  before = "‸",
  keys = "x'",
  after = "x'‸",
})
