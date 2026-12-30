--- Rules and handlers added with `twain.add_rule()` and `twain.add_handler()`,
--- and where each goes in the lists the engine
--- builds.
---
--- Additions are kept apart from the built-in lists and merged in when the
--- engine composes a list (`place_rules`, `place_handlers`), so the order
--- of `setup()` and `add_*()` calls does not matter. Each addition goes
--- right before the entry named in its `before`, or first in the list when
--- `before` is nil or names nothing there. Adding the same name again
--- replaces the earlier addition in place.
local M = {}

--- Options of `add_rule()` and `add_handler()`.
---@class twain.AddOpts
---@field filetypes? string[] only in these filetypes (the filetype at the cursor, so an injected language counts); default: everywhere twain is on
---@field before? string name of the rule (or handler of the same phase) to run right before; default: before all

--- An addition as stored: the function is already wrapped for its
--- filetypes.
---@class twain.Added
---@field name string
---@field fn function
---@field before? string

---@type twain.Added[] rules added with `add_rule()`, oldest first
local rules = {}

---@type table<twain.Phase, twain.Added[]> handlers added with `add_handler()`, oldest first
local handlers = { open = {}, enter = {}, backspace = {} }

--- Restricts a rule or handler to some filetypes: the wrapper has no
--- opinion (nil) elsewhere. Without filetypes the function is returned as
--- is.
---@generic F: function
---@param fn F
---@param filetypes? string[]
---@return F
local function for_filetypes(fn, filetypes)
  if not filetypes then
    return fn
  end
  return function(ctx)
    if vim.tbl_contains(filetypes, ctx.filetype) then
      return fn(ctx)
    end
  end
end

--- A new list: `entries` with the added ones placed right before their
--- `before` entry, or first. `entries` is not changed. An addition can name
--- another addition in `before`, as long as that one was added earlier.
---@param entries { name: string }[]
---@param added twain.Added[]
---@param field "rule"|"handle"
---@return table[]
local function compose(entries, added, field)
  local result = vim.list_extend({}, entries)
  for _, entry in ipairs(added) do
    local position = 1
    for i, existing in ipairs(result) do
      if existing.name == entry.before then
        position = i
        break
      end
    end
    table.insert(result, position, { name = entry.name, [field] = entry.fn })
  end
  return result
end

--- Adds an entry, replacing the one added before under the same name (in
--- its old position among the additions).
---@param list twain.Added[]
---@param entry twain.Added
local function put(list, entry)
  for i, existing in ipairs(list) do
    if existing.name == entry.name then
      list[i] = entry
      return
    end
  end
  table.insert(list, entry)
end

--- Stores a rule; see `twain.add_rule()`. Raises an error for arguments
--- of the wrong type.
---@param name string
---@param rule twain.Rule
---@param opts? twain.AddOpts
function M.add_rule(name, rule, opts)
  vim.validate("name", name, "string")
  vim.validate("rule", rule, "function")
  opts = opts or {}
  put(rules, {
    name = name,
    fn = for_filetypes(rule, opts.filetypes),
    before = opts.before,
  })
end

--- Stores a handler of a phase; see `twain.add_handler()`. Raises an
--- error for an unknown phase or arguments of the wrong type.
---@param phase twain.Phase
---@param name string
---@param handle fun(ctx: twain.Context): string?
---@param opts? twain.AddOpts
function M.add_handler(phase, name, handle, opts)
  vim.validate("phase", phase, function(p) return handlers[p] ~= nil end, "open, enter or backspace")
  vim.validate("name", name, "string")
  vim.validate("handle", handle, "function")
  opts = opts or {}
  put(handlers[phase], {
    name = name,
    fn = for_filetypes(handle, opts.filetypes),
    before = opts.before,
  })
end

--- A new list: `list` with the added rules in their places.
---@param list twain.NamedRule[]
---@return twain.NamedRule[]
function M.place_rules(list) return compose(list, rules, "rule") end

--- A new list: `list` with the added handlers of `phase` in their places.
---@param phase twain.Phase
---@param list twain.Handler[]
---@return twain.Handler[]
function M.place_handlers(phase, list) return compose(list, handlers[phase], "handle") end

--- Names of what was added, for `:checkhealth twain`; handlers as
--- "<phase>:<name>".
---@return { rules: string[], handlers: string[] }
function M.names()
  local handler_names = {}
  for phase, list in pairs(handlers) do
    for _, entry in ipairs(list) do
      table.insert(handler_names, phase .. ":" .. entry.name)
    end
  end
  table.sort(handler_names)
  return {
    rules = vim.tbl_map(function(entry) return entry.name end, rules),
    handlers = handler_names,
  }
end

return M
