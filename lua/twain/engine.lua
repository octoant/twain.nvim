--- The decisions: whether to pair, and what a key types instead.
---
--- `twain.insert.actions` handles the key and asks this module before it
--- acts, in three steps:
---   1. `at_cursor(pair)`: the context of the key press, or nil where
---      twain is off (then the key types itself);
---   2. `handle(phase, ctx)`: the keys a handler wants instead, if any;
---   3. `decide(ctx)`: for an opening character no handler took, whether
---      its closing partner goes in.
---
--- The lists of rules and handlers are composed per filetype from the shared
--- ones, what the language at the cursor adds (`twain.languages`) and
--- what was added with `add_rule`/`add_handler` (`twain.additions`).
--- Composing them is done once per filetype and cached; `reset()` forgets
--- them when the options or the additions change.
local additions = require("twain.additions")
local config = require("twain.config")
local context = require("twain.context")
local languages = require("twain.languages")
local switch = require("twain.switch")
local treesitter = require("twain.treesitter")

local M = {}

--- Composed lists, per "<kind>:<filetype>": "rules:lua", "enter:html", ...
---@type table<string, table>
local cache = {}

--- Forgets the composed rules and handlers, and the resolved languages,
--- after something they depend on changed: `setup()`, `add_rule()`,
--- `add_handler()`. The next key press composes them again.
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
--- position. Rules added with `add_rule()` go where they asked to be
--- (`before`), or first. `twain.rules` is required here rather than at
--- the top, so it loads with the first pair, not with the plugin.
---@param filetype string
---@return twain.NamedRule[]
local function rules_for(filetype)
  return cached("rules:" .. filetype, function()
    local rules = require("twain.rules")
    local list = vim.list_extend(vim.list_extend({}, rules.meaning), rules.of_language(M.language(filetype)))
    return additions.place_rules(vim.list_extend(list, rules.position))
  end)
end

-- stylua: ignore

--- The module holding the shared handlers of each phase (its `builtin`
--- list), run after the language's own handlers. Required on first use.
---@type table<twain.Phase, string?>
local SHARED_HANDLERS = {
  open      = "twain.handlers.open",
  enter     = "twain.handlers.enter",
  backspace = "twain.handlers.backspace",
}

--- Handlers of a phase for a filetype, in the order they are asked: the
--- language's own (`language.open`, `.enter`, `.backspace`), then the
--- shared ones. Handlers added with `add_handler()` go where they asked to
--- be (`before`), or first. The shared handlers read the language's data
--- (`tags`, `blocks`, `block_end`, ...) from the context, so one list serves
--- every language.
---@param phase twain.Phase
---@param filetype string
---@return twain.Handler[]
local function handlers_for(phase, filetype)
  return cached(phase .. ":" .. filetype, function()
    local list = vim.list_extend({}, M.language(filetype)[phase] or {})
    if SHARED_HANDLERS[phase] then
      vim.list_extend(list, require(SHARED_HANDLERS[phase]).builtin)
    end
    return additions.place_handlers(phase, list)
  end)
end

--- The first answer that is not nil, asking the entries in order and
--- skipping the ones turned off by name: how rules and handlers are run.
--- An entry is called only when the ones before it had no opinion, so a
--- cheap rule placed early can spare an expensive one (treesitter) later.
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

--- The context at the cursor, with the filetype and language there: an
--- injected language that is turned on, or else the buffer's.
---
--- Nil where twain is off, and the key then types itself:
---   * turned off by the switch, see `twain.switch`;
---   * a prompt buffer (pickers, input boxes), where pairs get in the way;
---   * a filetype that `languages` does not turn on.
---   * a filetype at the cursor that `languages` does not turn on. This is
---     decided at the cursor, not per buffer: a Rust block in Markdown is on
---     when "rust" is listed, whatever "markdown" is.
---@param pair string two characters, e.g. "()", or "" for a key such as <CR>
---@return twain.Context?
function M.at_cursor(pair)
  if not switch.is_on() or vim.bo.buftype == "prompt" then
    return nil
  end
  local filetype = treesitter.filetype_at_cursor()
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

-- stylua: ignore

--- The keys the first handler of a phase wants for a context, or nil when
--- no handler takes the key and it does what it usually does (pair, step
--- over, split a pair, delete a pair).
---@param phase twain.Phase
---@param ctx twain.Context
---@return string? keys
function M.handle(phase, ctx)
  return first_answer(handlers_for(phase, ctx.filetype), "handle", ctx)
end

--- What is configured, for `:checkhealth twain`: names turned off, rules
--- and handlers added, filetypes turned on and filetypes with a built-in
--- language.
---@return { off: string[], added_rules: string[], added_handlers: string[], languages: string[], builtin: string[] }
function M.describe()
  local added = additions.names()
  return {
    off = config.disable,
    added_rules = added.rules,
    added_handlers = added.handlers,
    builtin = languages.builtin(),
    languages = languages.enabled(),
  }
end

return M
