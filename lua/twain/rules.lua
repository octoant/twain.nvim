--- Rules deciding whether typing an opening character also inserts its
--- closing one.
---
--- Each rule is a function of the context (`twain.Context`) that answers
--- `true` (pair), `false` (type only the character) or `nil` (no opinion).
--- The engine asks them in order: the first answer wins, and when no rule
--- answers the pair goes in. A rule therefore only speaks up when it knows;
--- most of the time it returns nil.
---
--- Order matters. Rules about *what the character means* run first: an
--- escaped `\(`, a quote inside a string, an apostrophe in `don't`, then the
--- rules of the language (`<` of generics, `'` of Rust lifetimes). Rules
--- about *where it is typed* run last: what follows the cursor, whether a
--- closing character is already waiting. Meaning comes first because it can
--- rule out a pair whatever the position, while position only matters for
--- a character that really opens something.
---
--- `M.meaning` and `M.position` hold the rules shared by every language. A
--- language describes its own with data (`language.rules`, see
--- `twain.PairRule`); `M.of_language` turns that data into rules that run
--- between the two lists. Rules added with `twain.add_rule()` are placed
--- by `twain.additions`. Every rule has a name that `disable` turns off.
local text = require("twain.text")

local M = {}

-- =============================================================================
-- Rules about what the typed character means
-- =============================================================================

--- An opening character right after an odd number of backslashes is
--- escaped: `\(` in a pattern and `\"` in a string are literal characters,
--- not pairs. An even number (`\\(`) escapes the backslash itself, so the
--- character opens a pair as usual (no opinion).
---@type twain.Rule
local function escaped(ctx)
  if text.escaped(ctx.before) then
   return false
  end
end

--- A quote typed inside a string or a comment never opens a new string:
--- there it closes the string, is part of the text (`it's` in a comment) or
--- is escaped. With a treesitter parser the syntax tree says where the
--- cursor is. Without one, an odd number of unescaped quotes of the same
--- kind before the cursor on the line means a string is open and this quote
--- closes it.
---@type twain.Rule
local function quote_in_text(ctx)
  if ctx.kind ~= "quote" then
    return
  end
  if ctx.syntax then
    return false
  end
  -- No parser: an odd number of quotes before the cursor means this one closes
  if not ctx.has_parser and text.count_unescaped(ctx.before, ctx.open) % 2 == 1 then
    return false
  end
end

--- Whether `value` is in `list`, where `"*"` stands for every value and nil
--- for none: the shape of `language.string_prefixes` entries.
---@param list string[]|"*"|nil
---@param value string
---@return boolean
local function contains(list, value)
  return list == "*" or (type(list) == "table" and vim.tbl_contains(list, value))
end

--- Right after an identifier a quote is an apostrophe (`don't`) or a prime
--- (`x'` in Haskell or maths), so it does not pair. The exception is an
--- identifier that the language lists as a prefix of that quote in
--- `string_prefixes` (`f"` and `rb'` in Python, `"*"` for any), which starts
--- a string and pairs. Answers false or true, never nil: right after a
--- word, this rule alone decides for a quote.
---@type twain.Rule
local function quote_after_word(ctx)
  if ctx.kind ~= "quote" or ctx.word == "" then
    return
  end
  local prefixes = (ctx.language.string_prefixes or {})[ctx.open]
  return contains(prefixes, ctx.word) or false
end

--- Rules about what the character means, shared by every language; run
--- first, before the rules of the language.
---@type twain.NamedRule[]
M.meaning = {
  { name = "escaped",          rule = escaped },
  { name = "quote_in_text",    rule = quote_in_text },
  { name = "quote_after_word", rule = quote_after_word },
}

-- =============================================================================
-- Rules about where the character is typed
-- =============================================================================

--- What may follow the cursor for a fresh pair to read naturally; nothing,
--- whitespaces, a closing bracket, `>` or punctuation that ends an
--- expression. Before anything else (`foo`, `"bar"`, `[1]`) the user is
--- most likely wrapping existing code, so the closer would be in the way.
local PAIRABLE_NEXT = "^[%s%)%]%}>,;:]$"

--- Pair only where the closing character fits: at the end of the line,
--- before whitespace, a closing bracket or punctuation (`PAIRABLE_NEXT`), or
--- a bracket typed inside a string right before its closing quote
--- (`"f(‸"`). Before `foo`, `"bar"` or `[1]` the user is wrapping existing
--- code, so the character is typed alone. Never answers true: where the
--- closer fits, the next rules still have their say.
---@type twain.Rule
local function next_char(ctx)
  if ctx.next == "" or ctx.next:match(PAIRABLE_NEXT) then
    return
  end
  if ctx.next:match("[\"'`]") and ctx.kind == "bracket" and ctx.syntax == "string" then
    return
  end
  return false
end

--- The line already has a closing character waiting for this opening one:
--- `foo‸bar)` + `(` gives `foo(bar)`, not `foo()bar)`.
---
--- It counts the closers after the cursor that nothing after the cursor
--- opens, and the openers before the cursor that nothing before it closes.
--- When more closers wait than openers claim them, one of them belongs to
--- the bracket being typed, so it does not pair. Brackets inside string
--- literals do not count (`text.without_strings`), except when the cursor
--- is itself inside a string, where the quotes around it would pair up the
--- wrong way and the line is counted as is. Only brackets: quotes have no
--- direction to count.
---@type twain.Rule
local function balance(ctx)
  if ctx.kind ~= "bracket" then
    return
  end
  -- Inside a string the quotes around the cursor do not pair up: count as is
  local strip = ctx.syntax == "string" and function(line) return line end or text.without_strings
  local waiting = text.unmatched_closes(strip(ctx.after), ctx.open, ctx.close)
  if waiting == 0 then
    return
  end
  if waiting > text.unmatched_opens(strip(ctx.before), ctx.open, ctx.close) then
    return false
  end
end

--- `balance` across the lines around the cursor: a closing character on a
--- line below that no opening one claims is waiting for this one.
---
--- Reads up to 100 lines on each side (`ctx.lines_above`,
--- `ctx.lines_below`), with strings and comments removed
--- (`text.code_only`), so the bracket typed while fixing a multi-line call
--- does not get a second closer. Balanced code in between cancels out.
--- Skipped inside strings, where brackets are text.
---
--- ```
--- if x then
---   foo‸         + `(` gives `foo(`: the `)` below is waiting for it
---     a, b)
--- ```
---@type twain.Rule
local function balance_block(ctx)
  if ctx.kind ~= "bracket" or ctx.syntax == "string" then
    return
  end
  local after = text.code_only(ctx.after .. "\n" .. ctx.lines_below)
  local waiting = text.unmatched_closes(after, ctx.open, ctx.close)
  if waiting == 0 then
    return
  end
  local before = text.code_only(ctx.lines_above .. "\n" .. ctx.before)
  if waiting > text.unmatched_opens(before, ctx.open, ctx.close) then
    return false
  end
end

--- Rules about where the character is typed, shared by every language; run
--- last, after the rules of the language.
---@type twain.NamedRule[]
M.position = {
  { name = "next_char",     rule = next_char },
  { name = "balance",       rule = balance },
  { name = "balance_block", rule = balance_block },
}

-- =============================================================================
-- Rules of a language, from its data
-- =============================================================================

--- Whether the text matches at least one of the Lua patterns; false for a
--- nil or empty list.
---@param str string
---@param patterns string[]?
---@return boolean
local function matches_any(str, patterns)
  for _, pattern in ipairs(patterns or {}) do
    if str:match(pattern) then
      return true
    end
  end
  return false
end

--- The rule a language describes with data (`twain.PairRule`).
---
--- It only looks at its own character (`data.char`) and has no opinion on
--- the others. For that character it checks, in this order:
---   1. `always_after`: the text before the cursor matches one: pair (true).
---   2. `not_after`: it matches one: do not pair (false).
---   3. `after`: when given, it must match one, or no pair (false).
--- Otherwise it has no opinion and the shared rules about position decide.
---
--- ```lua
--- -- Java: `<` opens generics only after a type name or `::`
--- generics = { char = "<", after = { "%f[%w_]%u[%w_]*$", "::[%w_]*$" } }
--- ```
---@param data twain.PairRule
---@return twain.Rule
local function from_data(data)
  return function(ctx)
    if ctx.open ~= data.char then
      return
    end
    if matches_any(ctx.before, data.always_after) then
      return true
    end
    if matches_any(ctx.before, data.not_after) then
      return false
    end
    if data.after and not matches_any(ctx.before, data.after) then
      return false
    end
  end
end

--- The rules of a language (`language.rules`, a table keyed by name) as a
--- list of named rules, in the order the engine asks them.
---
--- A table entry is data (`twain.PairRule`) and becomes a rule through
--- `from_data`; a function entry is a rule as is. A `false` entry is how the
--- options remove a built-in rule (`rules = { generics = false }`) and is
--- skipped. Entries with `always_after` come first, so that "always" in one
--- rule is not cut short by a "never" in another; within each group the
--- order is by name, which keeps it the same from one run to the next
--- (`pairs()` has no order).
---@param language twain.Language
---@return twain.NamedRule[]
function M.of_language(language)
  local names = {}
  for name, entry in pairs(language.rules or {}) do
    if entry then
      table.insert(names, name)
    end
  end
  local function says_always(name)
    local entry = language.rules[name]
    return type(entry) == "table" and entry.always_after ~= nil
  end
  table.sort(names, function(a, b)
    if says_always(a) ~= says_always(b) then
      return says_always(a)
    end
    return a < b
  end)
  return vim.tbl_map(function(name)
    local entry = language.rules[name]
    if type(entry) == "table" then
      entry = from_data(entry)
    end
    return { name = name, rule = entry }
  end, names)
end

return M
