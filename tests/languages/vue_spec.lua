filetype("vue")
case("> closes the tag", {
  before = "‸",
  keys = "<template>",
  after = "<template>‸</template>",
})
case("component with a binding", {
  before = "‸",
  keys = '<MyComp :a="b">',
  after = '<MyComp :a="b">‸</MyComp>',
})
case("void element", {
  before = "‸",
  keys = "<img>",
  after = "<img>‸",
})
case("self-closing component", {
  before = "‸",
  keys = "<MyComp />",
  after = "<MyComp />‸",
})
