--- The template is the hand-written quide. Two lines in it are markers that
--- this script replaces with text taken from the code, so that part of the
--- help cannot drift from what the code does:
---
---   {{OPTIONS}}  every option of `twain.config.schema`: its default and its
---                description;
---   {{API}}      every function of `lua/twain.lua`: its signature, its
---                doc comment and its `@param`/`@return` lines.
---
--- `make doc-check` runs this script and fails when doc/ changed, so a
--- change to an option or to the public API that is not in the help shows
--- up in CI.

local root = vim.fn.fnamemodify(debug.getinfo(1, "S").source:sub(2), ":p:h:h")
vim.opt.rtp:prepend(root)

local WIDTH = 78
local TEMPLATE = root .. "/etc/doc-template.txt"
local OUTPUT = root .. "/doc/twain.txt"
local API_FILE = root .. "/lua/twain.lua"

---@param path string
---@return string
local function read(path)
  local file = assert(io.open(path, "r"))
  local text = file:read("*a")
  file:close()
  return text
end

---@param path string
---@param text string
local function write(path, text)
  local file = assert(io.open(path, "w"))
  file:write(text)
  file:close()
end

--- `left` and a help tag on one line, the tag flush right at `WIDTH`; the
--- tag goes on a line of its own above when both do not fit.
---@param left string
---@param tag string without the stars
---@return string[]
local function heading(left, tag)
  tag = "*" .. tag .. "*"
  if #left + 1 + #tag <= WIDTH then
    return { left .. (" "):rep(WIDTH - #left - #tag) .. tag }
  end
  return { (" "):rep(WIDTH - #tag) .. tag, left }
end

--- Breaks `text` into lines of at most `WIDTH` columns, the first starting
--- with `first` and the rest with `rest` (a hanging indent).
---@param text string
---@param first string
---@param rest string
---@return string[]
local function wrap(text, first, rest)
  local lines, line = {}, first
  for word in text:gmatch("%S+") do
    if line ~= first and line ~= rest and #line + 1 + #word > WIDTH then
      lines[#lines + 1] = line
      line = rest .. word
    elseif line == first or line == rest then
      line = line .. word
    else
      line = line .. " " .. word
    end
  end
  lines[#lines + 1] = line
  return lines
end

--- Doc comment lines (without `--- `) as help text indented by `indent`:
--- a ```lua fence becomes a `>lua` block, as help files mark code.
---@param lines string[]
---@param indent string
---@return string[]
local function body(lines, indent)
  local out, in_code = {}, false
  for _, line in ipairs(lines) do
    local fence = line:match("^```(%w*)$")
    if fence and not in_code then
      out[#out + 1] = indent .. ">" .. fence
      in_code = true
    elseif line == "```" and in_code then
      out[#out + 1] = "<"  -- the end of a code block is in the first column
      in_code = false
    elseif line == "" then
      out[#out + 1] = ""
    else
      out[#out + 1] = indent .. (in_code and "    " or "") .. line
    end
  end
  return out
end

--- A multi-line `[[ ]]` description without the indentation its lines
--- share, and without the blank first and last line.
---@param text string
---@return string[]
local function dedent(text)
  local lines = vim.split(vim.trim(text), "\n", { plain = true })
  local margin
  for i = 2, #lines do
    local indent = lines[i]:match("^%s*")
    if lines[i] ~= indent and (not margin or #indent < #margin) then
      margin = indent
    end
  end
  for i = 2, #lines do
    lines[i] = lines[i]:sub(#(margin or "") + 1)
  end
  return lines
end

--- {{OPTIONS}}: one entry per option, in alphabetical order.
---@return string[]
local function options()
  local schema = require("twain.config").schema
  local names = vim.tbl_keys(schema)
  table.sort(names)
  local out = {}
  for _, name in ipairs(names) do
    local option = schema[name]
    if #out > 0 then
      out[#out + 1] = ""
    end
    vim.list_extend(out, heading(name, "twain-option-" .. name))
    vim.list_extend(out, body(dedent(option.description), "    "))
    out[#out + 1] = ""
    out[#out + 1] = "    Default: >lua"
    for _, line in ipairs(vim.split(vim.inspect(option.default), "\n", { plain = true })) do
      out[#out + 1] = "        " .. line
    end
    out[#out + 1] = "<"
  end
  return out
end

--- The type at the start of `text` and the rest: a word (`string?`,
--- `twain.Config|{}`), or a function type with its parameters and return
--- type, which hold spaces (`fun(ctx: twain.Context): string?`).
---@param text string
---@return string type, string rest
local function split_type(text)
  if not vim.startswith(text, "fun(") then
    local type, rest = text:match("^(%S+)%s*(.*)$")
    return type, rest
  end
  local close = assert(select(2, text:find("%b()")), "unbalanced " .. text)
  local ret = text:sub(close + 1):match("^:%s*%S+")
  local stop = close + (ret and #ret or 0)
  return text:sub(1, stop), vim.trim(text:sub(stop + 1))
end

--- `@param name type text` -> name, type, text.
---@param text string
---@return string? name, string type, string text
local function parse_param(text)
  local name, rest = text:match("^@param ([%w_]+%??) (.*)$")
  if not name then
    return nil, "", ""
  end
  return name, split_type(rest)
end

--- The public functions of `lua/twain.lua` with the doc comment right above
--- each, in the order of the file.
---@return { name: string, args: string[], doc: string[], params: { name: string, type: string, text: string }[], returns: { type: string, text: string }[] }[]
local function api_functions()
  local functions, comment = {}, {}
  for line in (read(API_FILE) .. "\n"):gmatch("(.-)\n") do
    local doc = line:match("^%-%-%- ?(.*)$")
    local name, args = line:match("^function M%.([%w_]+)%((.-)%)")
    if doc then
      comment[#comment + 1] = doc
    elseif name then
      local entry = { name = name, args = {}, doc = {}, params = {}, returns = {} }
      for arg in args:gmatch("[%w_]+") do
        entry.args[#entry.args + 1] = arg
      end
      for _, text in ipairs(comment) do
        local param, type, rest = parse_param(text)
        local ret_type, ret_text
        if text:match("^@return ") then
          ret_type, ret_text = split_type(text:sub(#"@return " + 1))
        end
        if param then
          entry.params[#entry.params + 1] = { name = param, type = type, text = rest }
        elseif ret_type then
          entry.returns[#entry.returns + 1] = { type = ret_type, text = ret_text }
        elseif not text:match("^@") then
          entry.doc[#entry.doc + 1] = text
        end
      end
      functions[#functions + 1] = entry
      comment = {}
    else
      comment = {}
    end
  end
  return functions
end

--- {{API}}: one entry per public function.
---@return string[]
local function api()
  local out = {}
  for _, fn in ipairs(api_functions()) do
    local args = vim.tbl_map(function(arg) return "{" .. arg .. "}" end, fn.args)
    if #out > 0 then
      out[#out + 1] = ""
    end
    vim.list_extend(
      out,
      heading(("twain.%s(%s)"):format(fn.name, table.concat(args, ", ")), "twain." .. fn.name .. "()")
    )
    vim.list_extend(out, body(fn.doc, "    "))
    if #fn.params > 0 then
      out[#out + 1] = ""
      out[#out + 1] = "    Parameters: ~"
      for _, param in ipairs(fn.params) do
        -- `name?` marks an optional parameter; shown on the type, as `type?`
        local name = param.name:gsub("%?$", "")
        local type = param.type
        if name ~= param.name and type:sub(-1) ~= "?" then
          type = type:find("|", 1, true) and "(" .. type .. ")?" or type .. "?"
        end
        local text = vim.trim(("• {%s} (`%s`) %s"):format(name, type, param.text))
        vim.list_extend(out, wrap(text, "      ", "        "))
      end
    end
    for _, ret in ipairs(fn.returns) do
      out[#out + 1] = ""
      out[#out + 1] = "    Return: ~"
      vim.list_extend(out, wrap(vim.trim(("(`%s`) %s"):format(ret.type, ret.text)), "      ", "        "))
    end
  end
  return out
end

local generated = { OPTIONS = options, API = api }
local lines = {}
for line in (read(TEMPLATE)):gmatch("(.-)\n") do
  local marker = line:match("^{{(%u+)}}$")
  if marker then
    vim.list_extend(lines, assert(generated[marker], "unknown marker " .. line)())
  else
    lines[#lines + 1] = line
  end
end
for i, line in ipairs(lines) do
  lines[i] = line:gsub("%s+$", "")
  assert(
    vim.fn.strdisplaywidth(lines[i]) <= WIDTH or lines[i]:match("^%s"),
    ("line %d is wider that %d: %s"):format(i, WIDTH, lines[i])
  )
end
vim.fn.mkdir(root .. "/doc", "p")
write(OUTPUT, table.concat(lines, "\n") .. "\n")
-- Fails on a duplicate tag, as `:helptags` would for the user
vim.cmd.helptags(vim.fn.fnameescape(root .. "/doc"))
io.stdout:write("doc/twain.txt generated\n")
