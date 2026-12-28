--- The report of `:checkhealth twain`. Since Neovim 0.13 it is written
--- asynchronously; the filetype is set last, when the report is complete.
local function health()
  vim.cmd("silent! bwipeout! | checkhealth twain")
  vim.wait(5000, function() return vim.bo.filetype == "checkhealth" end)
  return table.concat(vim.api.nvim_buf_get_lines(0, 0, -1, false), "\n")
end

setup({ languages = { "lua", "rust" }, disable = { "fly" } })
case("load the keys", {
  before = "‸",
  keys = "(",
  after = "(‸)",
})
local text = health()
check("shows what is turned off", text:find("turned off: fly", 1, true) ~= nil, text)
check("shows the languages on", text:find("languages on: lua, rust", 1, true) ~= nil, text)
check("no warning about the keys", text:find("mapped by something else", 1, true) == nil, text)

vim.keymap.set("i", "(", "()<Left>")
text = health()
check(
  "warns when ( is mapped by something else",
  text:find("( in Insert mode is mapped by something else", 1, true) ~= nil,
  text
)

setup({ languages = {} })
text = health()
check("warns when nothing is on", text:find("no filetype turned on", 1, true) ~= nil, text)
