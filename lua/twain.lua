--- This is the public entry point. It holds the functions a user calls from
--- their config (`setup`, `is_enabled`, `enable`, `disable`, `toggle`,
--- `add_rule`, `add_handler`, `language`) and nothing else: the work is done
--- by the modules it delegates to.
---
--- ```lua
--- require("twain").setup({
---   disable = { "fly" },
---   languages = { "lua", "rust", python = { triple_quotes = { '"' } } },
--- })
--- ```
---
--- Loading is lazy on purpose. `setup()` only validates and stores the
--- options; the keys are mapped on the first `InsertEnter` or
--- `CmdlineEnter`, so a session that never types pays nothing beyond
--- reading this file. Built-in languages load later still, the first time a
--- buffer of their filetype needs them (see `twain.languages`).
local M = {}

--- Augroup of the one-shot autocmd that maps the keys. Recreated with
--- `clear = true` on every `setup()`, so calling `setup()` twice never maps
--- the keys twice.
local AUGROUP = "twain.load"

--- Stores the options and arranges for the keys to be mapped on first use.
---
--- Safe to call more than once: each call replaces the options as a whole
--- (they are not merged with the previous call's) and forgets every cached
--- decision, so a changed `languages` takes effect in buffers already open.
---@param opts? twain.Config|{} see `twain.config` for every option
function M.setup(opts)
  require("twain.config").setup(opts)
  require("twain.engine").reset()

  vim.api.nvim_create_autocmd({ "InsertEnter", "CmdlineEnter" }, {
    group = vim.api.nvim_create_augroup(AUGROUP, { clear = true }),
    callback = function()
      -- Not `once = true`: it holds per event, so the first `:` after the
      -- first InsertEnter would map the keys again, over the user's own.
      -- Clearing the group removes the autocmd for both events.
      vim.api.nvim_create_augroup(AUGROUP, { clear = true })
      require("twain.insert").setup()
    end,
  })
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
---
--- This only lifts a switch set by `disable` or `toggle`: a filetype that
--- `languages` does not list stays off.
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

--- Adds a rule (or replaces the one added under the same name).
---
--- A rule decides whether an opening character gets its closing partner.
--- It answers `true` (pair), `false` (type the character alone) or `nil`
--- (no opinion, ask the next rule). Rules run in order and the first answer
--- wins; when none answers, the pair goes in. Added rules run before every
--- built-in rule, or right before the built-in rule named in `opts.before`.
---
--- ```lua
--- require("twain").add_rule("sql_strings", function(ctx)
---   if ctx.syntax == "string" then return false end
--- end, { filetypes = { "sql" } })
--- ```
---@param name string identifies the rule: adding the same name again replaces it, and `disable = { name }` turns it off
---@param rule twain.Rule called with the context of the key press (`twain.Context`)
---@param opts? twain.AddOpts `filetypes` limits where it runs, `before` places it
function M.add_rule(name, rule, opts)
  require("twain.additions").add_rule(name, rule, opts)
  require("twain.engine").reset()
end

--- Adds a handler of a key phase (or replaces the one added under the same
--- name).
---
--- Phases are what a key does: `"open"` (an opening character or a trigger
--- character is typed), `"enter"` (<CR>) and `"backspace"` (<BS>). A handler
--- returns the keys to type instead of the key, or nil to let the next
--- handler, and finally the default behavior, decide. Returned keys are fed
--- as typed text through an expression mapping, so use the moves of
--- `twain.keycodes` (`left(n)`, `right(n)`) to keep undo and `.` whole.
---
--- ```lua
--- -- `{` + `{` in Vue gives `{{ ‸ }}`
--- require("twain").add_handler("open", "mustache", function(ctx)
---   if ctx.open == "{" and ctx.prev == "{" and ctx.next == "}" then
---     return "{  }" .. require("twain.keycodes").left(2)
---   end
--- end, { filetypes = { "vue" } })
--- ```
---@param phase twain.Phase which key the handler is about
---@param name string identifies the handler: adding the same name again replaces it, and `disable = { name }` turns it off
---@param handle fun(ctx: twain.Context): string? the keys to type instead, or nil
---@param opts? twain.AddOpts `filetypes` limits where it runs, `before` places it
function M.add_handler(phase, name, handle, opts)
  require("twain.additions").add_handler(phase, name, handle, opts)
  require("twain.engine").reset()
end

--- What the filetype's language adds, as twain uses it: the built-in
--- language (if any) with the user's `languages.<filetype>` table merged
--- over it, plus the trigger characters derived from its blocks and tags.
--- An empty table when the filetype is not turned on. Meant for inspecting
--- a configuration, for example `:lua =require("twain").language("html")`.
---@param filetype string
---@return twain.Language
function M.language(filetype) return require("twain.engine").language(filetype) end

return M
