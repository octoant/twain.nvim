filetype("eruby")
case("<%= tag", {
  before = "‸",
  keys = "<%= x",
  after = "<%= x‸ %>",
})
case("< alone is plain", {
  before = "‸",
  keys = "<a",
  after = "<a‸",
})
case("<BS> deletes an empty tag", {
  before = "‸",
  keys = "<%<BS>x",
  after = "x‸",
})
