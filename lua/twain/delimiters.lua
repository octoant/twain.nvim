--- The pairs every language has: three brackets and three quotes. They are
--- always mapped and always pair (subject to the rules).
local M = {}

---@type table<string, string> opening bracket -> closing bracket
M.BRACKETS = { ["("] = ")", ["["] = "]", ["{"] = "}" }

---@type table<string, true> quotes, each its own closing character
M.QUOTES = { ['"'] = true, ["'"] = true, ["`"] = true }

--- Whether `pair` is one of the shared bracket pairs: "()", "[]" or "{}".
---@param pair string
---@return boolean
function M.is_bracket_pair(pair)
  return #pair == 2 and M.BRACKETS[pair:sub(1, 1)] == pair:sub(2, 2)
end

--- Whether `pair` is one of the shared pairs: a bracket pair or a quote
--- doubled (`""`, `''`, ` `` `).
---@param pair string
---@return boolean
function M.is_pair(pair)
  local open, close = pair:sub(1, 1), pair:sub(2, 2)
  return M.is_bracket_pair(pair) or (#pair == 2 and M.QUOTES[open] == true and open == close)
end

return M
