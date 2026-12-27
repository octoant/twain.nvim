-- Pairs on the : command line, not in searches.

--- Types `keys` on the : command line holding `before`, and expects `after`.
--- `‸` marks the cursor in both, as in `case`.
local function cmdline_case(name, spec)
  local at = assert(spec.before:find("‸", 1, true), "no cursor ‸")
  vim.g.text, vim.g.pos = spec.before:gsub("‸", ""), at
  vim.g.line = nil
  local start = ":<Cmd>call setcmdline(g:text, g:pos)<CR>"
  local finish = "<Cmd>let g:line = getcmdline() | let g:pos = getcmdpos()<CR><C-c>"
  vim.api.nvim_feedkeys(vim.keycode(start .. spec.keys .. finish), "mtx", false)
  local line = vim.g.line or ""
  local got = line:sub(1, vim.g.pos - 1) .. "‸" .. line:sub(vim.g.pos)
  check(name, got == spec.after, got)
end

cmdline_case("( pairs", {
  before = "echo f‸",
  keys = "(",
  after = "echo f(‸)",
})
cmdline_case("( pairs and ) steps over", {
  before = "let x = ‸",
  keys = "(1 + 2)",
  after = "let x = (1 + 2)‸",
})
cmdline_case("quote pairs", {
  before = "let x = ‸",
  keys = "'",
  after = "let x = '‸'",
})
cmdline_case("quote steps over its pair", {
  before = "echo ‸",
  keys = '"a"',
  after = 'echo "a"‸',
})
cmdline_case("apostrophe after a word stays single", {
  before = "echo ‸",
  keys = "don'",
  after = "echo don'‸",
})
cmdline_case("escaped bracket", {
  before = "echo ‸",
  keys = "\\(",
  after = "echo \\(‸",
})
cmdline_case("no pair before a word", {
  before = "echo ‸x",
  keys = "(",
  after = "echo (‸x",
})
cmdline_case("<BS> deletes the pair", {
  before = "echo f‸",
  keys = "(<BS>",
  after = "echo f‸",
})

vim.cmd("enew!")
vim.api.nvim_buf_set_lines(0, 0, -1, false, { "a(b" })
vim.api.nvim_feedkeys(vim.keycode("/(b<CR>"), "mtx", false)
check("searches are left alone", vim.fn.getreg("/") == "(b", vim.fn.getreg("/"))

setup({ disable = { "cmdline" } })
cmdline_case("turned off by name", {
  before = "echo f‸",
  keys = "(",
  after = "echo f(‸",
})

setup()
vim.g.twain = false
cmdline_case("turned off by vim.g.twain", {
  before = "echo f‸",
  keys = "(",
  after = "echo f(‸",
})
vim.g.twain = nil
