filetype("markdown")
case("``` opens a fence", {
  before = "‸",
  keys = "```",
  after = "```‸\n```",
})
case("apostrophe in a word", {
  before = "‸",
  keys = "don't",
  after = "don't‸",
})
case("quote after a space pairs", {
  before = "say ‸",
  keys = '"',
  after = 'say "‸"',
})
case("( pairs", {
  before = "‸",
  keys = "(",
  after = "(‸)",
})
