local M = {}

--- Stores the options and arranges for the keys to be mapped of first use.
---
--- Safe to call more than once: each call replaces the options as a whole
--- (they are not merged with the previous call's) and forgets every cached
--- decision.
---@param opts? twain.Config|{} see `twain.config` for every option
function M.setup(opts)
  require("twain.config").setup(opts)
  require("twain.engine").reset()
end

--- Sets the on/off switch and tells the user what changed.
---
--- The switch is a variable, not a mapping change: the keys stay mapped and
--- each key press reads `vim.b.twain` and `vim.g.twain` (see `engine.at_cursor`).
--- A buffer's own value wins over the global one, so a buffer can be on while
--- twain is off everywhere else, and the reverse.
---@param on boolean
---@param buffer? boolean true: the current buffer only (`vim.b.twain`); otherwise everywhere (`vim.g.twain`)
local function set(on, buffer)
  if buffer then
    vim.b.twain = on
  else
    vim.g.twain = on
  end
  local scope = buffer and "twain (buffer)" or "twain"
  vim.notify(("%s: %s"):format(scope, on and "on" or "off"), vim.log.levels.INFO)
end

--- Turns twain on, everywhere or in the current buffer.
---@param buffer? boolean true: the current buffer only
function M.enable(buffer) set(true, buffer) end

--- Turns twain off, everywhere or in the current buffer. Every key then types
--- itself, as if twain were not installed.
---@param buffer? boolean true: the current buffer only
function M.disable(buffer) set(false, buffer) end

--- Toggles twain, everywhere or in the current buffer.
---
--- Only an explicit `false` counts as off: an unset variable is on, so the
--- first toggle always turns twain off.
---@param buffer? boolean true: the current buffer only
function M.toggle(buffer)
  local current = vim.g.twain
  if buffer then
    current = vim.b.twain
  end
  set(current == false, buffer)
end

return M
