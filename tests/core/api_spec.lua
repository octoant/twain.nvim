-- add_rule, add_handler, disable, and turning twain off.
local twain = require("twain")
filetype("lua")

twain.add_rule("no_parens_in_sql", function(ctx)
  if ctx.open == "(" then
    return false
  end
end, { filetypes = { "sql" } })
case("rule: in its filetype", {
  before = "‸",
  keys = "(",
  after = "(‸",
  filetype = "sql",
})
case("rule: not elsewhere", {
  before = "‸",
  keys = "(",
  after = "(‸)",
})

twain.add_rule("always", function(ctx)
  if ctx.open == "(" then
    return true
  end
end, { before = "next_char" })
case("rule before next_char wins", {
  before = "‸foo",
  keys = "(",
  after = "(‸)foo",
})
twain.add_rule("always", function() end, { before = "next_char" })
case("a rule added again under its name replaces it", {
  before = "‸foo",
  keys = "(",
  after = "(‸foo",
})

twain.add_handler("open", "mustache", function(ctx)
  if ctx.open == "{" and ctx.prev == "{" and ctx.next == "}" then
    return "{  }" .. require("twain.keycodes").left(2)
  end
end, { filetypes = { "vue" } })
case("handler: in its filetype", {
  before = "‸",
  keys = "{{x",
  after = "{{ x‸ }}",
  filetype = "vue",
})
case("handler: not elsewhere", {
  before = "‸",
  keys = "{{",
  after = "{{‸}}",
})

setup({ languages = { "html", lua = { triple_quotes = { "'" } } } })
check("language(): the built-in one", vim.tbl_contains(twain.language("html").tags.void, "br"))
check("language(): options merged", vim.deep_equal(twain.language("lua").triple_quotes, { "'" }))
check("language(): empty when off", vim.tbl_isempty(twain.language("python")), twain.language("python"))

setup({ disable = { "split_string", "space" } })
case("disable: a handler by name", {
  before = [[x = "abc‸def"]],
  keys = "<CR>",
  after = [[
    x = "abc
    ‸def"
  ]],
})
case("disable: a behavior by name", {
  before = "‸",
  keys = "f( ",
  after = "f( ‸)",
})

setup()
vim.g.twain = false
case("vim.g.twain = false", {
  before = "‸",
  keys = "(",
  after = "(‸",
})
vim.g.twain = nil

vim.cmd("enew!")
vim.bo.filetype = "lua"
vim.cmd("silent Twain! disable")
vim.api.nvim_feedkeys(vim.keycode("i(<Esc>"), "mtx", false)
check(":Twain! disable: this buffer off", vim.api.nvim_get_current_line() == "(")
case(":Twain! disable: other buffers on", {
  before = "‸",
  keys = "(",
  after = "(‸)",
})
vim.cmd("silent Twain disable")
case(":Twain disable: everywhere off", {
  before = "‸",
  keys = "(",
  after = "(‸",
})
vim.cmd("silent Twain toggle")
case(":Twain toggle: back on", {
  before = "‸",
  keys = "(",
  after = "(‸)",
})
