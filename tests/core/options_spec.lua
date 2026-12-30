-- `languages`: nothing on unless listed; names, tables, false and groups.
local languages = require("twain.languages")

setup({
  languages = {
    "lua",
    "typescript",
    "jinja",
    "prose",
    twig = false,
    python = { triple_quotes = { '"' } },
  },
})
case("listed by name", {
  before = "‸",
  keys = "(",
  after = "(‸)",
  filetype = "lua",
})
case("not listed: off", {
  before = "‸",
  keys = "(",
  after = "(‸",
  filetype = "java",
})
case("table merged over the built-in", {
  before = "‸",
  keys = "f'",
  after = "f'‸'",
  filetype = "python",
})
case("table replaces a list", {
  before = "‸",
  keys = "'''",
  after = "'''‸'",
  filetype = "python",
})
case("group: typescript turns on tsx", {
  before = "‸",
  keys = "Array<",
  after = "Array<‸>",
  filetype = "typescriptreact",
})
case("group: a member set to false stays off", {
  before = "‸",
  keys = "(",
  after = "(‸",
  filetype = "twig",
})
case("group: prose turns on gitcommit", {
  before = "‸",
  keys = "(",
  after = "(‸)",
  filetype = "gitcommit",
})
check("enabled() lists the members", vim.tbl_contains(languages.enabled(), "htmldjango"), languages.enabled())
check(
  "builtin() lists groups and members",
  vim.tbl_contains(languages.builtin(), "prose") and vim.tbl_contains(languages.builtin(), "twig")
)

setup({ languages = { "lua", zig = { pairs = { ["|"] = "|" } } } })
case("a language of your own", {
  before = "‸",
  keys = "|",
  after = "|‸|",
  filetype = "zig",
})

setup({ languages = {} })
case("nothing listed: off", {
  before = "‸",
  keys = "(",
  after = "(‸",
  filetype = "lua",
})

check(
  "prompt buffers are off",
  (function()
    vim.cmd("enew!")
    vim.bo.buftype = "prompt"
    return require("twain.engine").at_cursor("") == nil
  end)()
)

-- a language's values come through `languages.<name>`
setup({
  languages = {
    java = { rules = { generics = { after = { "%f[%w_]%a[%w_]*$" } } } },
  },
})
case("rule data merged over the built-in", {
  before = "‸",
  keys = "list<",
  after = "list<‸>",
  filetype = "java",
})
setup({ languages = { java = { rules = { generics = false } } } })
case("rule removed with false", {
  before = "‸",
  keys = "a <",
  after = "a <‸>",
  filetype = "java",
})
setup({ languages = { "java" }, disable = { "generics" } })
case("rule turned off by name", {
  before = "‸",
  keys = "a <",
  after = "a <‸>",
  filetype = "java",
})
setup({ languages = { html = { tags = { void = { "br", "my-el" } } } } })
case("tag values merged over the built-in", {
  before = "‸",
  keys = "<my-el>",
  after = "<my-el>‸",
  filetype = "html",
})
case("a list replaces the built-in one", {
  before = "‸",
  keys = "<img>",
  after = "<img>‸</img>",
  filetype = "html",
})
setup({ languages = { lua = { block_end = { after = { "%f[%w_]then$" } } } } })
case("block_end values merged over the built-in", {
  before = [[
    for i = 1, 2 do‸
  ]],
  keys = "<CR>x",
  after = [[
    for i = 1, 2 do
      x‸
  ]],
  filetype = "lua",
})
setup({
  languages = {
    zig = {
      string_concat = { operator = "++" },
      block_end = { text = "}", after = { "{$" } },
    },
  },
})
case("a language of your own with data only", {
  before = "x = ‸",
  keys = "a",
  after = "x = a‸",
  filetype = "zig",
})
setup({
  languages = { jinja = { blocks = { { open = "{{ ", close = " }}" } } } },
})
case("blocks: a list of your own", {
  before = "‸",
  keys = "{{x",
  after = "{{ x‸ }}",
  filetype = "jinja",
})
case("blocks: the list replaces the built-in one", {
  before = "‸",
  keys = "{%",
  after = "{%‸}",
  filetype = "jinja",
})
local triggers = { "@" }
setup({ languages = { jinja = { triggers = triggers } } })
languages.get("jinja")
check("triggers: your list is not changed", vim.deep_equal(triggers, { "@" }), triggers)
setup({
  languages = { zig = { filetypes = { "zon" }, pairs = { ["|"] = "|" } } },
})
case("filetypes of your own language", {
  before = "‸",
  keys = "|",
  after = "|‸|",
  filetype = "zon",
})
setup({ languages = { jinja = { filetypes = { "twig" } } } })
case("filetypes replaced: twig still on", {
  before = "‸",
  keys = "{%",
  after = "{% ‸ %}",
  filetype = "twig",
})
case("filetypes replaced: liquid off", {
  before = "‸",
  keys = "(",
  after = "(‸",
  filetype = "liquid",
})
setup({
  languages = {
    zig = {
      pairs = { ["|"] = "|" },
      rules = { closures = { char = "|", after = { "[%(,=]%s*$" } } },
      string_concat = { operator = "++" },
    },
  },
})
case("README zig: closure pairs", {
  before = "f(‸",
  keys = "|",
  after = "f(|‸|",
  filetype = "zig",
})
case("README zig: | elsewhere does not", {
  before = "a ‸",
  keys = "|",
  after = "a |‸",
  filetype = "zig",
})
