--- The keys twain types, in one place, already turned into the bytes
--- Neovim expects (`vim.keycode`).
---
--- Handlers return these from expression mappings. Cursor moves within a
--- line go through `<C-g>U`: a plain <Left> in Insert mode starts a new undo
--- step and makes `.` repeat only the text typed after it, while `<C-g>U`
--- keeps the whole insertion one change. A handler of your own should build
--- its keys from here for the same reason.
local M = {}

local LEFT  = vim.keycode("<C-g>U<Left>")
local RIGHT = vim.keycode("<C-g>U<Right>")

--- Moves the cursor `n` characters left (default 1) without breaking undo.
---@param n? integer
---@return string
function M.left(n) return LEFT:rep(n or 1) end

--- Moves the cursor `n` characters right (default 1) without breaking undo.
---@param n? integer
---@return string
function M.right(n) return RIGHT:rep(n or 1) end

--- Runs Lua from a key sequence without leaving Insert mode: `<Cmd>` does
--- not change mode and does not break the insertion. Used to fix the indent
--- after a split, once the new lines exist.
---@param code string
---@return string
function M.lua(code) return vim.keycode("<Cmd>lua " .. code .. "<CR>") end

--- Keys as typed, for handlers that return them.
M.CR    = vim.keycode("<CR>")
M.BS    = vim.keycode("<BS>")
M.DEL   = vim.keycode("<Del>")
M.SPACE = " "

--- Expands an Insert-mode abbreviation, as a typed <Space> would.
M.ABBREVIATION = vim.keycode("<C-]>")

--- To the end of the line above. Breaks undo, so it is only used right
--- after a <CR> of the same handler, where a new line was started anyway.
M.UP_END = vim.keycode("<Up><End>")

--- A fresh line below the line above: after <CR>, the line between two
--- halves, indented for a block by 'autoindent' or the indent expression.
M.OPEN_ABOVE = vim.keycode("<Up><End><CR>")

--- `{‸}` + this: the closing half on its own line, the cursor on an indented
--- line between.
---
--- ```
--- {‸}   gives   {
---                 ‸
---               }
--- ```
M.SPLIT = M.CR .. M.OPEN_ABOVE

--- Cursor moves on the command line, where `<C-g>U` does not apply and
--- there is no undo to keep whole.
M.cmdline = { LEFT = vim.keycode("<Left>"), RIGHT = vim.keycode("<Right>") }

return M
