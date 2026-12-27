filetype("cpp")
case("#include <", {
  before = "‸",
  keys = "#include <vector",
  after = "#include <vector‸>",
})
case("generics", {
  before = "‸",
  keys = "std::vector<",
  after = "std::vector<‸>",
})
case("comparison: no pair", {
  before = "a ‸",
  keys = "<",
  after = "a <‸",
})
case("raw string prefix", {
  before = "‸",
  keys = 'R"',
  after = 'R"‸"',
})
case("/** closes */", {
  before = "‸",
  keys = "/**<CR>x",
  after = [[
    /**
     * x‸
     */
  ]],
})
case("<CR> splits a string", {
  before = [[
    auto s = "abc‸def";
  ]],
  keys = "<CR>",
  after = [[
    auto s = "abc"
    "‸def";
  ]],
  parser = "cpp",
})
case( "<CR> in a raw string does not split", {
  before = 'auto s = R"(abc‸def)";',
  keys = "<CR>",
  after = 'auto s = R"(abc\n‸def)";',
  parser = "cpp",
})
