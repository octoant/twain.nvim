# Changelog

## [0.9.0](https://github.com/octoant/twain.nvim/compare/v0.8.0...v0.9.0) (2026-12-30)


### Features

* add :checkhealth twain ([6f78284](https://github.com/octoant/twain.nvim/commit/6f78284f0721839b7f9e624d2eecd4a98fcb7c1137c9e7f7a17e96d4a8cd5c9c))
* add rules and handlers of your own ([b7aecd3](https://github.com/octoant/twain.nvim/commit/b7aecd3e1d310d027de797d0e6e164939216f06e9e1aae921dd0ad04814dc31b))
* apply embedded languages at the cursor ([6d19097](https://github.com/octoant/twain.nvim/commit/6d19097831bfec5c344a7018e69f9e71412f339479b02759bdcc33069710debf))
* blocks and fences typed at once ([e86e65f](https://github.com/octoant/twain.nvim/commit/e86e65f9eeebfaf00ed3129d30a31e7898f8866148f0477361e9bd5f6b9821f7))
* close and split markup tags ([479b7d6](https://github.com/octoant/twain.nvim/commit/479b7d6267533c59d06407cfbb3a32e924fd65610f29a5cea17a973a9e62da82))
* open triple-quoted strings ([ad6f6f1](https://github.com/octoant/twain.nvim/commit/ad6f6f1530f280e8cba3c835a3347c83e4f48d7002d637b1825118759087f8ab))
* pair brackets and quotes on the command line ([8019011](https://github.com/octoant/twain.nvim/commit/8019011b5ef461af3ada47e8e310f83bb088815c5c20879551f1414db637575e))
* split strings, end blocks and close doc comments on &lt;CR&gt; ([0fd0515](https://github.com/octoant/twain.nvim/commit/0fd05151101aec5b3f99009100d0d879e83368ac118df7ea51d71163707ba864))
* wrap the next expression ([e29c16a](https://github.com/octoant/twain.nvim/commit/e29c16a1fa414b0cb54418146ccee5da5af700f85729d2ec59c0889ab28a7257))


### Bug Fixes

* wrap non-ASCII characters whole ([f6dbdf6](https://github.com/octoant/twain.nvim/commit/f6dbdf6a2bcac68729b04e9d4168a3ac2c42a6b92ec2f371af690169faec88f2))


### Documentation

* generate the help file from the code ([4af7239](https://github.com/octoant/twain.nvim/commit/4af723906671ffe9e183ab9ed59fa6ec9ed9bc9784f11f785305044664022aed))
* write the README ([0f3b4d6](https://github.com/octoant/twain.nvim/commit/0f3b4d615502a6807e349df1b9cd62a0ee5a63b224076a8c097b347103061fe4))

## [0.8.0](https://github.com/octoant/twain.nvim/compare/v0.7.0...v0.8.0) (2026-12-27)


### Features

* more languages as data ([b7fbd66](https://github.com/octoant/twain.nvim/commit/b7fbd66ac2b30974e013a8e7873d9bf27d6d5449a51436c8d41a8701110ad233))

## [0.7.0](https://github.com/octoant/twain.nvim/compare/v0.6.0...v0.7.0) (2026-12-26)


### ⚠ BREAKING CHANGES

* twain is now off in every filetype that `languages` does not list. Add `languages = { "lua", ... }` to `setup()` to keep it on.

### Features

* add per-language pairs and rules ([e6a27ef](https://github.com/octoant/twain.nvim/commit/e6a27efa721f339b76d0cf824a24e4bb4717894065e249ad9a6b38e7d03c1f4a))

## [0.6.0](https://github.com/octoant/twain.nvim/compare/v0.5.0...v0.6.0) (2026-12-26)


### Features

* detect strings and comments with treesitter ([d430fec](https://github.com/octoant/twain.nvim/commit/d430fec4db4848668030a092bb66052b961cd3706034b0a9db2c44db8f17ed64))

## [0.5.0](https://github.com/octoant/twain.nvim/compare/v0.4.2...v0.5.0) (2026-12-26)


### Features

* edit pairs with &lt;CR&gt;, &lt;BS&gt; and &lt;Space&gt; ([86513e1](https://github.com/octoant/twain.nvim/commit/86513e1a9e4cb0d12c851d577662900fc5c853d5aab1ae8734069fa6b690370f))

## [0.4.2](https://github.com/octoant/twain.nvim/compare/v0.4.1...v0.4.2) (2026-12-26)


### Bug Fixes

* handle quotes typed after backslashes ([76feae3](https://github.com/octoant/twain.nvim/commit/76feae37896484001479400f520ca8e90629f072eabe197c267d3307a8124cb8))

## [0.4.1](https://github.com/octoant/twain.nvim/compare/v0.4.0...v0.4.1) (2026-12-26)


### Bug Fixes

* map the keys only once per session ([3a7c2a4](https://github.com/octoant/twain.nvim/commit/3a7c2a4a9d3a7c5b3346e1d40642ea6b035ddf3f2c328108b0b048c40632ea3e))

## [0.4.0](https://github.com/octoant/twain.nvim/compare/v0.3.0...v0.4.0) (2026-12-26)


### Features

* map brackets and quotes in Insert mode ([#10](https://github.com/octoant/twain.nvim/issues/10)) ([6540362](https://github.com/octoant/twain.nvim/commit/6540362e4b6cda777dcbcaa240bd768fd9c3e4ff3273f9511bd5d350ec1de93e))

## [0.3.0](https://github.com/octoant/twain.nvim/compare/v0.2.0...v0.3.0) (2026-12-26)


### Features

* add decision engine for pairing brackets and quotes ([92dc94e](https://github.com/octoant/twain.nvim/commit/92dc94ee6efc14972ed0de8e32fe0f21ed3e328ab0b9f6e415630449ee4a050e))

## [0.2.0](https://github.com/octoant/twain.nvim/compare/v0.1.0...v0.2.0) (2026-12-26)


### Features

* add setup options, user commands, and centralized logging ([#6](https://github.com/octoant/twain.nvim/issues/6)) ([ade878d](https://github.com/octoant/twain.nvim/commit/ade878d7eeb1d8353ab54bea017476a604412402aa0cb3ff560ebcf9dc1f2adc))

## 0.1.0 (2026-12-25)


### Documentation

* update project name in README ([537db92](https://github.com/octoant/twain.nvim/commit/537db92e9daab63d17f907e1d2f49257df2627eba5735ca3d351553b69ef202a))


### Miscellaneous

* release 0.1.0 ([e0ffb21](https://github.com/octoant/twain.nvim/commit/e0ffb210166de88e02620c1e7ac8752d5dbeccc572c85b969bca5273bc419942))
