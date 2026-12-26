-- Nothing loads before Insert mode; a language loads with its first buffer.
setup({ languages = { "lua", "rust" } })
check("no keys before InsertEnter", package.loaded["twain.insert"] == nil)
check("no language loaded yet", package.loaded["twain.languages.rust"] == nil)
case("pairs after InsertEnter", {
  before = "‸",
  keys = "(",
  after = "(‸)",
  filetype = "lua",
})
check("rust not loaded by a lua buffer", package.loaded["twain.languages.rust"] == nil)
case("rust closure", {
  before = "map(‸)",
  keys = "|",
  after = "map(|‸|)",
  filetype = "rust",
})
check("rust loaded with its buffer", package.loaded["twain.languages.rust"] ~= nil)
check("python never loaded", package.loaded["twain.languages.python"] == nil)
