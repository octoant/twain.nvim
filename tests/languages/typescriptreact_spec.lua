filetype("typescriptreact")
case("> closes the tag", {
  before = "return ‸",
  keys = '<div className="a">',
  after = 'return <div className="a">‸</div>',
})
case("expression attribute", {
  before = "‸",
  keys = "<button onClick={() => go()}>",
  after = "<button onClick={() => go()}>‸</button>",
})
case("arrow inside braces", {
  before = "‸",
  keys = "<b onClick={() =>",
  after = "<b onClick={() =>‸}",
})
case("fragment", {
  before = "return ‸",
  keys = "<>",
  after = "return <>‸</>",
})
case("member component", {
  before = "‸",
  keys = "<Foo.Bar>",
  after = "<Foo.Bar>‸</Foo.Bar>",
})
case("comparison", {
  before = "‸",
  keys = "if (a<b>c",
  after = "if (a<b>c‸)",
})
case("void element", {
  before = "‸",
  keys = "<img>",
  after = "<img>‸",
})
case("self-closing", {
  before = "‸",
  keys = "<Foo />",
  after = "<Foo />‸",
})
case("<CR> between the tags", {
  before = "‸",
  keys = "<ul><CR>x",
  after = [[
    <ul>
      x‸
    </ul>
  ]],
})
case("generic arrow function is not a tag", {
  before = "const f = ‸",
  keys = "<T,>(x: T) => x",
  after = "const f = <T,>(x: T) => x‸",
})
case("generics step over", {
  before = "‸",
  keys = "useState<string>",
  after = "useState<string>‸",
})
