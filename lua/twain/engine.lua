--- The decisions: whether to pair, and what a key types instead.
---
--- `twain.insert.actions` handles the key and asks this module before it
--- acts, in two steps:
---   1. `at_cursor(pair)`: the context of the key press, or nil where
---      twain is off (then the key types itself);
---   2. `decide(ctx)`: for an opening character, whether its closing
---      partner goes in.
---
--- The lists of rules are composed per filetype from the shared ones and what
--- the language at the cursor adds (`twain.languages`). Composing them is
--- done once per filetype and cached; `reset()` forgets them when the options
--- change.
local config = require("twain.config")
local context = require("twain.context")
local languages = require("twain.languages")
local switch = require("twain.switch")

local M = {}

--- Composed lists, per "<kind>:<filetype>": "rules:lua", ...
---@type table<string, table>
local cache = {}

--- Forgets the composed rules, and the resolved languages, after something
--- they depend on changed: `setup()`. The next key press composes them again.
function M.reset()
  cache = {}
  languages.reset()
end

--- What the filetype's language adds, resolved: built-in language and
--- options merged. An empty table where the filetype is off.
---@param filetype string
---@return twain.Language
function M.language(filetype) return languages.get(filetype) end

--- The cached value under `key`, built by `build` the first time.
---@param key string
---@param build fun(): table
---@return table
local function cached(key, build)
  if not cache[key] then
    cache[key] = build()
  end
  return cache[key]
end

--- Rules for a filetype, in the order they are asked: the shared rules about
--- meaning, the language's own (`language.rules`), the shared rules about
--- position. `twain.rules` is required here rather than at the top, so it
--- loads with the first pair, not with the plugin.
---@param filetype string
---@return twain.NamedRule[]
local function rules_for(filetype)
  return cached("rules:" .. filetype, function()
    local rules = require("twain.rules")
    local list = vim.list_extend(vim.list_extend({}, rules.meaning), rules.of_language(M.language(filetype)))
    return vim.list_extend(list, rules.position)
  end)
end

--- The first answer that is not nil, asking the entries in order and skipping
--- the ones turned off by name: how rules are run. An entry is called only
--- when the ones before it had no opinion, so a cheap rule placed early can
--- spare an expensive one (treesitter) later.
---@param entries { name: string }[]
---@param field "rule"|"handle"
---@param ctx twain.Context
---@return any
local function first_answer(entries, field, ctx)
  for _, entry in ipairs(entries) do
    if config.is_on(entry.name) then
      local answer = entry[field](ctx)
      if answer ~= nil then
        return answer
      end
    end
  end
end

--- The context at the cursor, with the buffer's filetype and language.
---
--- Nil where twain is off, and the key then types itself:
---   * turned off by the switch, see `twain.switch`;
---   * a prompt buffer (pickers, input boxes), where pairs get in the way;
---   * a filetype that `languages` does not turn on.
---@param pair string two characters, e.g. "()", or "" for a key such as <CR>
---@return twain.Context?
function M.at_cursor(pair)
  if not switch.is_on() or vim.bo.buftype == "prompt" then
    return nil
  end
  local filetype = vim.bo.filetype
  if not languages.is_on(filetype) then
    return nil
  end
  return context.new(pair, filetype, languages.get(filetype))
end

--- What the rules decide for a context: whether its pair goes in.
---
--- Always yes right before the same closing character (`(‸)` + `(`): the
--- inserted pair keeps the line balanced and the closer is stepped over
--- later, so asking the rules there would only cause surprises. Otherwise
--- the first rule that answers decides, and no answer means yes.
---@param ctx twain.Context
---@return boolean
function M.decide(ctx)
  if ctx.next == ctx.close then
    return true
  end
  local answer = first_answer(rules_for(ctx.filetype), "rule", ctx)
  return answer == nil or answer
end

return M
