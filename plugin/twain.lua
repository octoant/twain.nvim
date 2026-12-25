-- :Twain [toggle|enable|disable], with ! for the current buffer only.
if vim.g.loaded_twain then return end
vim.g.loaded_twain = true

local ACTIONS = { "toggle", "enable", "disable" }

vim.api.nvim_create_user_command("Twain", function(args)
  local action = args.fargs[1] or "toggle"
  if not vim.tbl_contains(ACTIONS, action) then
    vim.notify("Twain: expected toggle, enable or disable", vim.log.levels.ERROR)
    return
  end
  require("twain")[action](args.bang)
end, {
  nargs = "?",
  bang = true,
  complete = function() return ACTIONS end,
  desc = "Toggle, enable or disable twain (! for the current buffer)",
})
