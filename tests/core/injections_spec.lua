-- Inside an embedded language its own parts apply. The parsers needed
-- (markdown, c, lua and vim) ship with Neovim.
filetype("markdown")

setup({ languages = { "markdown", "c", "lua" } })
case("c block: #include < pairs", {
  before = [[
    ```c
    #include ‸
    ```
  ]],
  keys = "<",
  after = [[
    ```c
    #include <‸>
    ```
  ]],
  parser = "c",
  injections = true,
})
case("text next to a c block: < is plain", {
  before = [[
    Text here‸

    ```c
    #include
    ```
  ]],
  keys = " a<",
  after = [[
    Text here a<‸

    ```c
    #include
    ```
  ]],
  parser = "c",
  injections = true,
})
case("lua block: ' pairs", {
  before = [[
    ```lua
    local s = ‸
    ```
  ]],
  keys = "'",
  after = [[
    ```lua
    local s = '‸'
    ```
  ]],
  parser = "lua",
  injections = true,
})
case("text next to a lua block: apostrophe is plain", {
  before = [[
    Text here‸

    ```lua
    local s = 1
    ```
  ]],
  keys = " don'",
  after = [[
    Text here don'‸

    ```lua
    local s = 1
    ```
  ]],
  parser = "lua",
  injections = true,
})
case("c block: ( pairs", {
  before = [[
    ```c
    int x = 1;‸
    ```
  ]],
  keys = " f(",
  after = [[
    ```c
    int x = 1; f(‸)
    ```
  ]],
  parser = "c",
  injections = true,
})

setup({ languages = { "c" } })
case("markdown not listed: its text is off", {
  before = [[
    Text here‸

    ```c
    int x = 1;
    ```
  ]],
  keys = " (",
  after = [[
    Text here (‸

    ```c
    int x = 1;
    ```
  ]],
  parser = "c",
  injections = true,
})
case("markdown not listed: the c block is on", {
  before = [[
    ```c
    int x = 1;‸
    ```
  ]],
  keys = " f(",
  after = [[
    ```c
    int x = 1; f(‸)
    ```
  ]],
  parser = "c",
  injections = true,
})

setup({ languages = { "markdown" } })
case("lua not listed: markdown applies in its block", {
  before = [[
    ```lua
    local s = ‸
    ```
  ]],
  keys = "(",
  after = [[
    ```lua
    local s = (‸)
    ```
  ]],
  parser = "lua",
  injections = true,
})
case("c not listed: < is plain in its block", {
  before = [[
    ```c
    #include ‸
    ```
  ]],
  keys = "<",
  after = [[
    ```c
    #include <‸
    ```
  ]],
  parser = "c",
  injections = true,
})

setup({ languages = { "vim", "lua" } })
case("lua heredoc in vim: { pairs", {
  before = [[
    lua << EOF
    local t = ‸
    EOF
  ]],
  keys = "{",
  after = [[
    lua << EOF
    local t = {‸}
    EOF
  ]],
  filetype = "vim",
  parser = "vim",
  injections = true,
})

-- A block that appears after the buffer was opened maps its keys then
if has_parser("markdown") and has_parser("c") then
  local function maps_less_than()
    return vim.fn.maparg("<", "i", false, true).buffer == 1
  end
  setup({ languages = { "markdown", "c" } })
  vim.cmd("enew!")
  vim.bo.filetype = "markdown"
  vim.api.nvim_buf_set_lines(0, 0, -1, false, { "Intro" })
  vim.treesitter.get_parser(0):parse(true)
  check("no < mapping without a c block", not maps_less_than())
  vim.api.nvim_buf_set_lines(0, 1, -1, false, { "```c", "#include ", "```" })
  vim.treesitter.get_parser(0):parse(true)
  check("a c block typed later maps <", vim.wait(1000, maps_less_than))
else
  skip("a c block typed later maps <", "no markdown or c parser")
end
