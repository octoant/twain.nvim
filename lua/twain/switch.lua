--- The on/off switch of twain: `vim.g.twain` everywhere and
--- `vim.b.twain` in one buffer.
---
--- The switch is a variable, not a mapping change: the keys stay mapped and
--- each key press asks `is_on()` (see `engine.at_cursor`). A buffer's own
--- value wins over the global one, like a `:setlocal` value over a `:set`
--- one, so a buffer can be on while twain is off everywhere else, and
--- the reverse. Only an explicit false is off: an unset switch is on.
---
--- `twain.enable`, `disable`, `toggle` and `is_enabled` are this module
--- in the public API. It sits apart from both so that the engine can ask
--- it without requiring the public module, which requires the engine.
local M = {}

--- Whether twain works in the current buffer: the buffer's switch when
--- it is set, else the global one.
---@return boolean
function M.is_on()
  local on = vim.b.twain
  if on == nil then
    on = vim.g.twain
  end
  return on ~= false
end

--- Sets the switch and tells the user what changed.
---@param on boolean
---@param buffer? boolean true: the current buffer only (`vim.b.twain`); otherwise everywhere (`vim.g.twain`)
function M.set(on, buffer)
  if buffer then
    vim.b.twain = on
  else
    vim.g.twain = on
  end
  local scope = buffer and "twain (buffer)" or "twain"
  require("twain.log").info("%s: %s", scope, on and "on" or "off")
end

--- Flips the switch. Everywhere, it flips the global switch: an unset one
--- is on, so the first toggle turns twain off. In the buffer, it flips
--- what is in effect there, the global switch included.
---@param buffer? boolean true: the current buffer only
function M.toggle(buffer)
  if buffer then
    M.set(not M.is_on(), true)
  else
    M.set(vim.g.twain == false, false)
  end
end

return M
