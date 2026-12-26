--- Messages to the user, through `vim.notify`.
---
--- Every message twain shows goes through here, so all of them carry the
--- same title and level names, and a test can catch them by replacing
--- `vim.notify`. Each function takes a format string and its arguments, as
--- `string.format` does:
---
--- ```lua
--- local log = require("twain.log")
--- log.warn("ignoring unknown option '%s'", name)
--- ```
---
--- Errors in what the user passed are raised with `error()` where they are
--- found instead: they stop the call that got the bad value.
local M = {}

---@param level integer a `vim.log.levels` value
---@param msg string a format string for `string.format`
---@param ... any its arguments
local function notify(level, msg, ...)
  vim.notify(msg:format(...), level, { title = "twain.nvim" })
end

--- Something the user may want to know, such as twain turned on or off.
---@param msg string
---@param ... any
function M.info(msg, ...) notify(vim.log.levels.INFO, msg, ...) end

--- Something twain ignored or worked around, such as an unknown option.
---@param msg string
---@param ... any
function M.warn(msg, ...) notify(vim.log.levels.WARN, msg, ...) end

--- Something that failed, such as a command called with a wrong argument.
---@param msg string
---@param ... any
function M.error(msg, ...) notify(vim.log.levels.ERROR, msg, ...) end

return M
