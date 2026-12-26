local M = {}

--- Stores the options and arranges for the keys to be mapped on first use.
---
--- Safe to call more than once: each call replaces the options as a whole
--- (they are not merged with the previous call's) and forgets every cached
--- decision.
---@param opts? twain.Config|{} see `twain.config` for every option
function M.setup(opts)
  require("twain.config").setup(opts)
  require("twain.engine").reset()
end

--- Whether twain works in the current buffer: the buffer's switch when
--- it is set, else the global one. Fits a statusline:
---
--- ```lua
--- require("twain").is_enabled() and "()" or ""
--- ```
---@return boolean
function M.is_enabled() return require("twain.switch").is_on() end

--- Turns twain on, everywhere or in the current buffer.
---@param buffer? boolean true: the current buffer only
function M.enable(buffer) require("twain.switch").set(true, buffer) end

--- Turns twain off, everywhere or in the current buffer. Every key then types
--- itself, as if twain were not installed.
---@param buffer? boolean true: the current buffer only
function M.disable(buffer) require("twain.switch").set(false, buffer) end

--- Toggles twain, everywhere or in the current buffer. In the buffer it
--- flips what is in effect there: with twain off everywhere, the first
--- `toggle(true)` turns the buffer on.
---@param buffer? boolean true: the current buffer only
function M.toggle(buffer) require("twain.switch").toggle(buffer) end

return M
