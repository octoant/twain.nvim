filetype("julia")
case('""" multi-line string', {
  before = "‸",
  keys = '"""',
  after = '"""‸"""',
})
case("( pairs", {
  before = "‸",
  keys = "f(",
  after = "f(‸)",
})
