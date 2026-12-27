-- `keys`: which optional keys are mapped. They are mapped once, on the
-- first InsertEnter, so this spec sets them before anything is typed.
vim.keymap.set("i", "<BS>", "<BS>", { desc = "someone else's" })
setup({ keys = { wrap = "<C-l>", space = false, cr = false } })
case("load the keys", {
  before = "‸",
  keys = "(",
  after = "(‸)",
})
check("keys.space = false leaves <Space> alone", vim.fn.maparg("<Space>", "i") == "")
check("keys.cr = false leaves <CR> alone", vim.fn.maparg("<CR>", "i") == "")
check("keys.wrap moves the wrap key", vim.fn.maparg("<C-l>", "i") ~= "" and vim.fn.maparg("<M-e>", "i") == "")
case("wrap on the new key", {
  before = "‸foo, y",
  keys = "(<C-l>",
  after = "(‸foo), y",
})
check("<BS> mapped by someone else is left alone", vim.fn.maparg("<BS>", "i", false, true).desc == "someone else's")
