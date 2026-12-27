-- prose: text, gitcommit, rst, org, norg, mail
for _, filetype in ipairs({ "text", "gitcommit", "rst", "org", "norg", "mail" }) do
  case("apostrophe in a word", {
    before = "‸",
    keys = "it's",
    after = "it's‸",
    filetype = filetype,
  })
  case("lone apostrophe", {
    before = "‸",
    keys = "'",
    after = "'‸",
    filetype = filetype,
  })
  case("( pairs", {
    before = "‸",
    keys = "(",
    after = "(‸)",
    filetype = filetype,
  })
end
