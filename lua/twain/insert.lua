--- Maps the Insert-mode keys to what `twain.insert.actions` does with
--- them. Runs once, on the first `InsertEnter` or `CmdlineEnter` after
--- `setup()`.
---
--- What gets mapped, and where:
---   * brackets and quotes, globally, always;
---   * <BS>, <CR> and <Space>, globally, when `keys` asks for them and
---     nothing else maps them;
---   * the wrap key, globally, when `keys.wrap` is set;
---   * the keys a language adds (`pairs`, `triggers`), per buffer, in each
---     buffer of that filetype.
--- Every mapping is an expression mapping: the action returns the keys to
--- type, and decides on every press whether twain is on there, so
--- turning twain off never needs to unmap anything. The command line has
--- its own, simpler pairs (`twain.cmdline`).
local actions = require("twain.insert.actions")
local closers = require("twain.closers")
local config = require("twain.config")
local delimiters = require("twain.delimiters")
local engine = require("twain.engine")

local M = {}

--- Augroup of the FileType autocmd that maps language keys per buffer.
local AUGROUP = "twain.insert"

--- Description of the mapping of an opening character. `:checkhealth
--- twain` looks for it to tell whether another plugin took the key over.
---@param open string
---@param close string
---@return string
function M.pair_description(open, close) return "Auto-pair " .. open .. close end

--- An Insert-mode expression mapping. `replace_keycodes = false`: the
--- actions return keys already converted by `twain.keycodes`, which must
--- not be converted twice.
---@param lhs string
---@param rhs fun(): string
---@param desc string
---@param buffer? integer a buffer-local mapping in this buffer; nil: global
local function map(lhs, rhs, desc, buffer)
  vim.keymap.set("i", lhs, rhs, { buffer = buffer, expr = true, replace_keycodes = false, desc = desc })
end

--- Maps a key globally, only when nothing else (a completion plugin, the
--- user) maps it in Insert mode at that moment. A mapping made later by
--- someone else simply replaces twain's.
---@param lhs string
---@param rhs fun(): string
---@param desc string
local function map_if_free(lhs, rhs, desc)
  if vim.fn.maparg(lhs, "i") == "" then
    map(lhs, rhs, desc)
  end
end

--- Maps each opening character to `actions.open` and each closing one to
--- `actions.close`.
---@param brackets table<string, string> opening -> closing
---@param buffer? integer a buffer-local mapping in this buffer; nil: global
local function map_brackets(brackets, buffer)
  for open, close in pairs(brackets) do
    map(open, function() return actions.open(open, close) end, M.pair_description(open, close), buffer)
    map(close, function() return actions.close(close) end, "Step over " .. close, buffer)
  end
end

--- Maps, in one buffer, the keys a language gives a meaning: both halves of
--- its pairs and its triggers. They go to `actions.language_key`, which
--- looks at the language at the cursor when the key is typed: in a Markdown
--- buffer with a Rust block, `|` pairs inside the block and is a plain
--- character outside it. Brackets and quotes are skipped, since their
--- global mappings already run the open handlers (`{` of a Jinja `{%`).
---@param bufnr integer
---@param filetype string
local function map_language_keys(bufnr, filetype)
  if not vim.api.nvim_buf_is_valid(bufnr) then
    return
  end
  local language = engine.language(filetype)
  local chars = vim.list_extend({}, language.triggers or {})
  for open, close in pairs(language.pairs or {}) do
    if close then
      vim.list_extend(chars, { open, close })
    end
  end
  for _, char in ipairs(chars) do
    -- Brackets and quotes are mapped everywhere and run the open handlers already
    local shared = delimiters.BRACKETS[char] or delimiters.QUOTES[char]
    if not shared then
      map(char, function() return actions.language_key(char) end, "Language key " .. char, bufnr)
    end
  end
end

--- Maps the keys of the buffer's language, and of each language it injects
--- (a ```rust block in Markdown) once one shows up. A filetype that is off
--- resolves to an empty language and maps nothing.
---@param bufnr integer
local function map_language(bufnr)
  map_language_keys(bufnr, vim.bo[bufnr].filetype)
  require("twain.treesitter").on_injection(bufnr, function(filetype) map_language_keys(bufnr, filetype) end)
end

--- Calls `callback` for every buffer loaded now (twain loads late, after
--- the first buffers got their filetype) and for every buffer whose
--- filetype is set from now on.
---@param callback fun(bufnr: integer)
local function on_filetype(callback)
  vim.api.nvim_create_autocmd("FileType", {
    group = vim.api.nvim_create_augroup(AUGROUP, { clear = true }),
    callback = function(ev) callback(ev.buf) end,
  })
  for _, bufnr in ipairs(vim.api.nvim_list_bufs()) do
    if vim.api.nvim_buf_is_loaded(bufnr) then
      callback(bufnr)
    end
  end
end

--- Maps the keys: the shared ones now, the ones of languages per buffer as
--- filetypes are set. `config.keys` says which optional keys to map. Also
--- sets up the command line and the tracking of inserted closers.
function M.setup()
  map_brackets(delimiters.BRACKETS)
  for quote in pairs(delimiters.QUOTES) do
    map(quote, function() return actions.open(quote, quote) end, M.pair_description(quote, quote))
  end
  if config.keys.bs then
    map_if_free("<BS>", actions.backspace, "Delete auto-pair")
  end
  if config.keys.cr then
    map_if_free("<CR>", actions.enter, "Split auto-pair")
  end
  if config.keys.space then
    map_if_free("<Space>", actions.space, "Pad auto-pair")
  end
  if config.keys.wrap then
    vim.keymap.set("i", config.keys.wrap, actions.wrap, { desc = "Wrap the next expression" })
  end
  require("twain.cmdline").setup()
  closers.setup()
  on_filetype(map_language)
end

return M
