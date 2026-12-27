filetype("toml")
case('""" multi-line string', {
  before = "‸",
  keys = '"""',
  after = '"""‸"""',
})
case("''' literal string", {
  before = "‸",
  keys = "'''",
  after = "'''‸'''",
})
case("[ table header", {
  before = "‸",
  keys = "[",
  after = "[‸]",
})
