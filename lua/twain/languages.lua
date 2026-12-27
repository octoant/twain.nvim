--- What each language adds. Nothing is on unless the options name it, like
--- nvim-treesitter's list of languages:
---   * `"rust"` or `rust = true`: on, with the built-in language as is;
---   * `rust = { ... }`: on, with the table merged over the built-in language
---     (tables deep-merged, lists replaced), or a language of your own;
---   * not named or `false`: twain is off in that filetype.
--- A language may name other filetypes that share it (`filetypes`): listing
--- it turns them on too, unless they are named themselves (`"jinja"` turns
--- on twig; `{ "jinja", twig = false }` does not).
--- Built-in languages live in `twain.languages.<name>` and load the first
--- time a buffer of a filetype needs them.
---
--- Resolving the language of a filetype (`M.get`) takes these steps, once
--- per filetype until `M.reset()`:
---   1. what `languages` says: the filetype's own entry, else the entry of
---      the listed language whose `filetypes` name it (its owner);
---   2. the built-in language: the filetype's own module, else its owner's;
---   3. the user's table deep-merged over the built-in one;
---   4. the trigger characters its `blocks` and `tags` need, added to
---      `triggers`, so that `twain.insert` maps them.
--- Built-in modules are data only and never change: the merge works on a
--- copy.
local config = require("twain.config")

local M = {}

local MODULES = "lua/twain/languages/%s.lua"

--- The language of a filetype that is off, or has nothing of its own: the
--- shared behavior only. One shared table, never modified.
---@type twain.Language
local NONE = {}

---@type table<string, twain.Language> resolved languages, per filetype
local cache = {}

---@type table<string, string|false> per filetype: the listed name whose `filetypes` include it
local owners = {}

--- Whether a built-in language module exists for `name`, on the whole
--- runtime path: a user can ship `lua/twain/languages/<name>.lua` in
--- their config and it counts as built in.
---@param name string
---@return boolean
local function has_module(name)
  return #vim.api.nvim_get_runtime_file(MODULES:format(name), false) > 0
end

--- The built-in language named `name`, or `NONE` without a module.
---@param name string
---@return twain.Language
local function module(name)
  return has_module(name) and require("twain.languages." .. name) or NONE
end

--- The filetypes a listed name also turns on: its built-in language's and
--- the ones its options add.
---@param name string
---@param setting twain.Language|boolean
---@return string[]
local function members(name, setting)
  local own = type(setting) == "table" and setting.filetypes or nil
  return own or module(name).filetypes or {}
end

--- The listed name that turns `filetype` on through its `filetypes`, if any.
--- Scans the listed languages once per filetype and caches the answer,
--- `false` included, so an unlisted filetype costs one scan only. Loading a
--- listed language's module to read its `filetypes` is the price; unlisted
--- languages are never loaded.
---@param filetype string
---@return string?
local function owner(filetype)
  if owners[filetype] == nil then
    owners[filetype] = false
    for name, setting in pairs(config.languages) do
      if setting and vim.tbl_contains(members(name, setting), filetype) then
        owners[filetype] = name
        break
      end
    end
  end
  return owners[filetype] or nil
end

--- What `languages` says about the filetype: its own entry, else its owner's.
---@param filetype string
---@return twain.Language|boolean|nil
local function setting(filetype)
  local own = config.languages[filetype]
  if own == nil and owner(filetype) then
    return config.languages[owner(filetype)]
  end
  return own
end

--- Whether `languages` turns the filetype on.
---@param filetype string
---@return boolean
function M.is_on(filetype) return setting(filetype) and true or false end

--- The built-in language of a filetype: its own module, else its owner's.
---@param filetype string
---@return twain.Language
local function builtin(filetype)
  if has_module(filetype) then
    return module(filetype)
  end
  local name = owner(filetype)
  return name and module(name) or NONE
end

--- What the filetype's language adds; an empty table when nothing.
---@param filetype string
---@return twain.Language
function M.get(filetype)
  if not cache[filetype] then
    local own = setting(filetype)
    if not own then
      cache[filetype] = NONE
    else
      local language = vim.tbl_deep_extend("force", {}, builtin(filetype), own == true and {} or own)
      -- A new list: the merge shares the user's own, which must not change
      language.triggers = vim.list_extend(
        vim.list_extend({}, language.triggers or {}),
        require("twain.handlers.open").triggers(language)
      )
      cache[filetype] = language
    end
  end
  return cache[filetype]
end

--- Forgets resolved languages, after the options changed.
function M.reset()
  cache, owners = {}, {}
end

--- Filetypes that are on, the ones languages share included, sorted.
---@return string[]
function M.enabled()
  local found = {}
  for name, value in pairs(config.languages) do
    for _, filetype in ipairs(vim.list_extend({ name }, value and members(name, value) or {})) do
      found[filetype] = M.is_on(filetype) or nil
    end
  end
  local list = vim.tbl_keys(found)
  table.sort(list)
  return list
end

--- Filetypes with a built-in language, the ones they share included, sorted:
--- what `languages` can turn on with a name.
---@return string[]
function M.builtin()
  local found = {}
  for _, path in ipairs(vim.api.nvim_get_runtime_file(MODULES:format("*"), true)) do
    local name = vim.fn.fnamemodify(path, ":t:r")
    found[name] = true
    for _, filetype in ipairs(module(name).filetypes or {}) do
      found[filetype] = true
    end
  end
  local list = vim.tbl_keys(found)
  table.sort(list)
  return list
end

return M
