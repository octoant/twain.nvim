--- `:checkhealth twain`: the Neovim version, whether twain is turned
--- off, keys that another plugin took over, and what the options configure
--- (names turned off, rules and handlers added, languages on and built in).
--- The most common mistake, an empty `languages`, gets a warning: twain
--- then does nothing at all.
local M = {}

--- Reports a list of names on one line, or nothing when it is empty.
---@param label string
---@param names string[]
local function report(label, names)
  if #names > 0 then
    vim.health.info(("%s: %s"):format(label, table.concat(names, ", ")))
  end
end

--- Warns about the keys twain always maps in Insert mode (the brackets
--- and `"`) that something else maps now: two auto-pair mechanisms on one
--- key insert two closers. A mapping is recognized as twain's by its
--- description (`twain.insert.pair_description`). Only checked once the
--- keys were mapped, after the first Insert mode.
local function check_keys()
  local insert = require("twain.insert")
  local own = vim.tbl_extend("error", require("twain.delimiters").BRACKETS, { ['"'] = '"' })
  for key, close in pairs(own) do
    local mapping = vim.fn.maparg(key, "i", false, true)
    if mapping.desc ~= insert.pair_description(key, close) then
      vim.health.warn(("%s in Insert mode is mapped by something else: two mechanisms fight over it"):format(key))
    end
  end
end

--- Runs the checks; called by `:checkhealth twain`.
function M.check()
  vim.health.start("twain")
  if vim.fn.has("nvim-0.12") == 0 then
    vim.health.error("twain needs Neovim >= 0.12")
    return
  end
  vim.health.ok("Neovim " .. tostring(vim.version()))
  if vim.g.twain == false then
    vim.health.warn("turned off (vim.g.twain = false)")
  end
  if package.loaded["twain.insert"] then
    check_keys()
  end
  local described = require("twain.engine").describe()
  report("turned off", described.off)
  report("rules added", described.added_rules)
  report("handlers added", described.added_handlers)
  if #described.languages == 0 then
    vim.health.warn('no filetype turned on, twain does nothing: languages = { "lua", "rust", ... }')
  end
  report("languages on", described.languages)
  report("built-in languages", described.builtin)
end

return M
