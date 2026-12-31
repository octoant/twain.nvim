<div align="center">

<img src="assets/icon.svg" width="160" alt="">

# twain.nvim

[![CI](https://github.com/octoant/twain.nvim/actions/workflows/ci.yml/badge.svg)](https://github.com/octoant/twain.nvim/actions/workflows/ci.yml)
[![Release](https://img.shields.io/github/v/release/octoant/twain.nvim)](https://github.com/octoant/twain.nvim/releases)
![Neovim](https://img.shields.io/badge/Neovim-0.12%2B-57A143?logo=neovim&logoColor=white)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)

</div>

Brackets and quotes for Neovim that know where they belong.

twain inserts the closing bracket or quote only where it belongs, steps over
only the closers it inserted itself, and makes `<CR>` and `<BS>` aware of the
language. One mechanism handles every key; small named rules and handlers make
the decisions; each language adds its own parts.

## Requirements

- Neovim >= 0.12
- Optional: treesitter parsers for the languages you edit. They make the
  decisions about strings and comments exact.

## Installation

With `vim.pack`:

```lua
vim.pack.add({ "https://github.com/octoant/twain.nvim" })

require("twain").setup({
  languages = {
    "lua",
    "python",
    "rust",
    "typescript",
    "html",
  },
})
```

With [lazy.nvim](https://github.com/folke/lazy.nvim):

```lua
{
  "octoant/twain.nvim",
  opts = {
    languages = {
      "lua",
      "python",
      "rust",
      "typescript",
      "html",
    },
  },
}
```

No lazy-loading is needed. `setup()` only stores the options; the keys are
mapped on the first `InsertEnter` or `CmdlineEnter`, and a language loads the
first time a buffer of its filetype needs it.

## Configuration

**Nothing is on until `languages` lists it**, like nvim-treesitter's list of
parsers. The defaults:

```lua
require("twain").setup({
  -- names of rules, handlers and behaviors to turn off
  disable = {},
  -- filetypes twain works in
  languages = {},
  -- keys mapped besides the brackets and quotes
  keys = {
    wrap = "<M-e>",  -- wraps the next expression; false: no key
    cr = true,       -- splits a pair, a string, closes a block
    bs = true,       -- deletes a pair, an empty block
    space = true,    -- pads a pair on both sides
  },
})
```

`<CR>`, `<BS>` and `<Space>` are left alone when another plugin already maps
them in Insert mode, so a completion plugin's `<CR>` wins.

## Commands

| Command                             | Does                                    |
|------------------------------------ | --------------------------------------- |
| `:Twain [toggle\|enable\|disable]`  | everywhere (`vim.g.twain`)              |
| `:Twain! [toggle\|enable\|disable]` | the current buffer only (`vim.b.twain`) |

A buffer's switch wins over the global one, like `:setlocal` over `:set`. The
same from Lua: `require("twain").toggle(buffer?)`, `enable`, `disable` and
`is_enabled()`, which fits a statusline.

## Similar plugins

- [nvim-autopairs](https://github.com/windwp/nvim-autopairs): the most widely
  used, with a rule API, treesitter checks and completion integration.
- [mini.pairs](https://github.com/nvim-mini/mini.pairs): small and minimal,
  pairs decided by the characters around the cursor.
- [ultimate-autopair.nvim](https://github.com/altermo/ultimate-autopair.nvim):
  many extensions: multiline pairs, fast wrap, the command line.
- [blink.pairs](https://github.com/saghen/blink.pairs): pairs and rainbow
  highlighting on a fast parser written in Rust.

twain differs in where the knowledge lives: each language is a table of data
(its generics, string prefixes, block ends, tags) that the same rules read, and
every rule and handler has a name you can turn off.

## Support

If twain saves you keystrokes, you can
[buy me a coffee](https://buymeacoffee.com/octoant).

## License

[MIT](LICENSE)
