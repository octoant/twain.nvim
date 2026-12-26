filetype("rust")
case("closure after (", {
  before = "map(‸)",
  keys = "|",
  after = "map(|‸|)",
})
case("closure parameters, then step over", {
  before = "map(‸)",
  keys = "|x|",
  after = "map(|x|‸)",
})
case("bitwise or: no pair", {
  before = "a ‸",
  keys = "|",
  after = "a |‸",
})
case("lifetime after &", {
  before = "‸",
  keys = "&'a",
  after = "&'a‸",
})
case("lifetime after <", {
  before = "struct S‸",
  keys = "<'a",
  after = "struct S<'a‸>",
})
case("generics", {
  before = "‸",
  keys = "Vec<",
  after = "Vec<‸>",
})
case("generics: step over", {
  before = "‸",
  keys = "Vec<u8> x",
  after = "Vec<u8> x‸",
})
case("comparison: no pair", {
  before = "a ‸",
  keys = "<",
  after = "a <‸",
})
case("byte string prefix", {
  before = "‸",
  keys = 'b"',
  after = 'b"‸"',
})
case("raw string prefix", {
  before = "‸",
  keys = 'r"',
  after = 'r"‸"',
})
