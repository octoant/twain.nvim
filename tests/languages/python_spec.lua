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
case('""" opens a block', {
  before = "‸",
  keys = '"""',
  after = '"""‸"""',
})
case("''' opens a block", {
  before = "‸",
  keys = "'''",
  after = "'''‸'''",
})
case('<BS> deletes an empty """', {
  before = "‸",
  keys = '"""<BS>x',
  after = "x‸",
})
case('<BS> in """ with text is plain', {
  before = "‸",
  keys = '"""ab<BS>',
  after = '"""a‸"""',
})
