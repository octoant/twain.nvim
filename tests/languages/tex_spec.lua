filetype("tex")
case("$ math", {
  before = "‸",
  keys = "$x$ y",
  after = "$x$ y‸",
})
case("$ after a word: no pair", {
  before = "‸",
  keys = "a$",
  after = "a$‸",
})
case("apostrophe in a word", {
  before = "‸",
  keys = "don't",
  after = "don't‸",
})
case("plaintex too", {
  before = "‸",
  keys = "$x",
  after = "$x‸$",
  filetype = "plaintex",
})
