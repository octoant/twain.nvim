filetype("html")
case("> closes the tag", {
  before = "‸",
  keys = "<div>",
  after = "<div>‸</div>",
})
case("text inside", {
  before = "‸",
  keys = "<p>x",
  after = "<p>x‸</p>",
})
case("attributes", {
  before = "‸",
  keys = '<a href="x">',
  after = '<a href="x">‸</a>',
})
case("> inside an attribute", {
  before = "‸",
  keys = '<a title="a>b">',
  after = '<a title="a>b">‸</a>',
})
case("custom element", {
  before = "‸",
  keys = "<my-el>",
  after = "<my-el>‸</my-el>",
})
case("void element", {
  before = "‸",
  keys = "<br>",
  after = "<br>‸",
})
case("self-closing", {
  before = "‸",
  keys = "<x-a />",
  after = "<x-a />‸",
})
case("closing tag", {
  before = "‸",
  keys = "</div>",
  after = "</div>‸",
})
case("already closed after the cursor", {
  before = "<b‸</b>",
  keys = ">",
  after = "<b>‸</b>",
})
case("nested tags of the same name", {
  before = "‸",
  keys = "<div><div>",
  after = "<div><div>‸</div></div>",
})
case("nested tags already closed after the cursor", {
  before = "<div><div‸</div></div>",
  keys = ">",
  after = "<div><div>‸</div></div>",
})
case("in a comment", {
  before = "<!-- ‸ -->",
  keys = "<div>",
  after = "<!-- <div>‸ -->",
})
case("after a comment", {
  before = "<!-- c -->‸",
  keys = "<i>",
  after = "<!-- c --><i>‸</i>",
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
case("<CR> between nested tags", {
  before = [[
    <div>
      ‸
    </div>
  ]],
  keys = "<ul><CR>x",
  after = [[
    <div>
      <ul>
        x‸
      </ul>
    </div>
  ]],
})
