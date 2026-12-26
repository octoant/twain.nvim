---@meta
-- Type definitions of twain, for lua-language-server. Never required at
-- runtime: `---@meta` tells the server this file only declares types.
--
-- The types that belong to one module are declared there (`twain.Config` in
-- config, `twain.Context` in context); the ones below are shared by several
-- modules and by users who write rules of their own.

--- Decides whether an opening character gets its closing partner. Answers
--- `true` (pair), `false` (type only the character) or `nil` (no opinion:
--- the next rule decides). The first rule that answers wins; with no answer
--- at all the pair goes in.
---@alias twain.Rule fun(ctx: twain.Context): boolean?

--- A rule with the name that turns it off (`disable = { name }`).
---@class twain.NamedRule
---@field name string turned off with `disable = { name }`
---@field rule twain.Rule
