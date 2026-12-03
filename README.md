# Chris nixvim config

Heavily inspired by

-   Neve
-   LunarVim

## Start from nix

```
nix run .
```

## Theming setup (optional, for noctalia users)

The `base16-noctalia` colorscheme hot-reloads from a noctalia-generated
palette. For it to live-track wallpaper changes, two files need to exist
outside this flake:

1. **`~/.config/nvim/lua/matugen-template.lua`** — input template with
   `{{colors.*.hex}}` placeholders that matugen fills in.
2. **`~/.config/noctalia/user-templates.toml`** — registers the template:

   ```toml
   [templates.nvim-base16]
   input_path  = "~/.config/nvim/lua/matugen-template.lua"
   output_path = "~/.config/nvim/lua/matugen.lua"
   post_hook   = "pkill -SIGUSR1 nvim"
   ```

Both files are typically managed by a dotfile manager (chezmoi in my
setup). Without them the flake still works — it falls back to a
hardcoded warm palette.

## Arduino setup (optional, once per machine)

`arduino_language_server` uses the host's `arduino-cli` and its config
file `~/.arduino15/arduino-cli.yaml`. Without that file the server exits
right away. For ESP32 boards:

```sh
arduino-cli config init
arduino-cli config add board_manager.additional_urls https://espressif.github.io/arduino-esp32/package_esp32_index.json
arduino-cli core update-index
arduino-cli core install esp32:esp32
# per sketch: the board comes from sketch.yaml
arduino-cli board attach -b esp32:esp32:esp32doit-devkit-v1 path/to/sketch
```

Libraries a sketch includes must be installed too (`arduino-cli lib install ...`),
otherwise clangd reports their headers as missing.

## Keybindings

### Leader Key
- **Leader**: `<Space>`

### Code Completion (blink.cmp, off in markdown buffers)
| Key | Mode | Description |
|-----|------|-------------|
| `<C-j>` / `<C-n>` | Insert | Select next completion item |
| `<C-k>` / `<C-p>` | Insert | Select previous completion item |
| `<Tab>` | Insert/Select | Smart next / snippet forward / fallback |
| `<S-Tab>` | Insert/Select | Smart previous / snippet backward / fallback |
| `<C-e>` | Insert | Hide completion menu |
| `<C-f>` | Insert | Scroll docs down |
| `<C-b>` | Insert | Scroll docs up |
| `<C-Space>` | Insert | Show menu / toggle docs |
| `<CR>` | Insert | Accept |

In the command line the menu opens by itself: `<Tab>` / `<S-Tab>` take the
next / previous entry, nothing is preselected, and `<Left>` / `<Right>` move
the cursor. `<CR>` runs the command as it stands.

### Window Management
| Key | Mode | Description |
|-----|------|-------------|
| `<C-h>` | Normal | Go to left window |
| `<C-j>` | Normal | Go to lower window |
| `<C-k>` | Normal | Go to upper window |
| `<C-l>` | Normal | Go to right window |
| `<leader>ww` | Normal | Switch to other window |
| `<leader>wd` | Normal | Delete window |
| `<leader>w-` | Normal | Split window below |
| `<leader>w\|` | Normal | Split window right |

### Buffer Management
| Key | Mode | Description |
|-----|------|-------------|
| `<Tab>` | Normal | Next buffer |
| `<S-Tab>` | Normal | Previous buffer |
| `<leader>bd` | Normal | Delete buffer (keeps the window and the explorer layout; asks before dropping unsaved changes) |
| `<leader>bb` | Normal | Switch to other buffer |
| `<leader>bo` | Normal | Close other buffers (asks for each one with unsaved changes) |
| `<leader>bp` | Normal | Toggle pin |
| `<leader>bP` | Normal | Delete non-pinned buffers |

Closing from bufferline (`<leader>bP`, mouse clicks) goes through
`Snacks.bufdelete` as well, so unsaved changes are never dropped silently.

### File Navigation (snacks.picker)
| Key | Mode | Description |
|-----|------|-------------|
| `<leader>ff` | Normal | Find files |
| `<leader>fr` | Normal | Recent files |
| `<leader>fb` | Normal | Buffers |
| `<leader>fa` | Normal | Live grep (alias of `<leader>ft`) |
| `<leader>ft` | Normal | Live grep |
| `<C-p>` | Normal | Git files |
| `<leader>gc` | Normal | Git commits |
| `<leader>gs` | Normal | Git status |

### Search (snacks.picker)
| Key | Mode | Description |
|-----|------|-------------|
| `<leader>sa` | Normal | Auto commands |
| `<leader>sb` | Normal | Current buffer fuzzy find |
| `<leader>sc` | Normal | Command history |
| `<leader>sC` | Normal | Commands |
| `<leader>sd` | Normal | Document diagnostics |
| `<leader>sD` | Normal | Workspace diagnostics |
| `<leader>sh` | Normal | Help pages |
| `<leader>sH` | Normal | Highlight groups |
| `<leader>sk` | Normal | Keymaps |
| `<leader>sM` | Normal | Man pages |
| `<leader>sm` | Normal | Jump to marks |
| `<leader>sR` | Normal | Resume last search |
| `<leader>sr` | Normal/Visual | Search and replace across the project (grug-far; files filter preset to the current extension, Visual selection becomes the search) |
| `<leader>st` | Normal | Todo comments (todo-comments' keywords, like `<leader>xt`) |
| `<leader>:` | Normal | Command history |
| `<leader>uC` | Normal | Colorscheme preview |

### LSP & Code Actions
| Key | Mode | Description |
|-----|------|-------------|
| `gd` | Normal | Go to definition |
| `gr` | Normal | Go to references (after `timeoutlen`, since Neovim's `grn`/`gra`/`grr`/`gri`/`grt`/`grx` defaults share the prefix) |
| `gD` | Normal | Go to declaration |
| `gI` | Normal | Go to implementation |
| `gT` | Normal | Go to type definition |
| `K` | Normal | Hover documentation |
| `[d` | Normal | Previous diagnostic (Neovim default, opens the diagnostic float) |
| `]d` | Normal | Next diagnostic (Neovim default, opens the diagnostic float) |
| `<leader>cw` | Normal | Workspace symbol |
| `<leader>cr` | Normal | Rename |
| `<leader>ca` | Normal/Visual | Code action (in Visual mode for the selection, e.g. extract function) |
| `<leader>cd` | Normal | Line diagnostics |
| `<leader>cf` | Normal | Format buffer |
| `<leader>cF` | Visual | Format selection |
| `<leader>uf` | Normal | Toggle format-on-save (global, `:FormatToggle`) |
| `<leader>uF` | Normal | Toggle format-on-save (buffer, `:FormatToggle!`) |

### Diagnostics (Trouble)
| Key | Mode | Description |
|-----|------|-------------|
| `<leader>x` | Normal | which-key group `+diagnostics/quickfix` |
| `<leader>xx` | Normal | Workspace diagnostics |
| `<leader>xX` | Normal | Buffer diagnostics |
| `<leader>xt` | Normal | Todo list |
| `<leader>xQ` | Normal | Quickfix list |

### Debugging (DAP)
| Key | Mode | Description |
|-----|------|-------------|
| `<leader>dB` | Normal | Breakpoint condition |
| `<leader>db` | Normal | Toggle breakpoint |
| `<leader>dc` | Normal | Continue |
| `<leader>da` | Normal | Run with Args (prompts for CLI args) |
| `<leader>dC` | Normal | Run to cursor |
| `<leader>dg` | Normal | Go to line (no execute) |
| `<leader>di` | Normal | Step into |
| `<leader>dj` | Normal | Down in stack |
| `<leader>dk` | Normal | Up in stack |
| `<leader>dl` | Normal | Run last |
| `<leader>do` | Normal | Step out |
| `<leader>dO` | Normal | Step over |
| `<leader>dp` | Normal | Pause |
| `<leader>dr` | Normal | Toggle REPL |
| `<leader>ds` | Normal | Session |
| `<leader>dt` | Normal | Terminate |
| `<leader>du` | Normal | DAP UI |
| `<leader>dw` | Normal | Widgets |
| `<leader>de` | Normal/Visual | Evaluate |

Python debugging uses `nvim-dap-python`. Java uses the "Debug (Attach) -
Remote" configuration: start the JVM with
`-agentlib:jdwp=transport=dt_socket,server=y,suspend=n,address=*:5005`, open a
`.java` file (jdtls must be running) and press `<leader>dc`. jdtls loads the
java-debug bundle from nixpkgs and provides the debug adapter.

### Harpoon (Quick Navigation)
| Key | Mode | Description |
|-----|------|-------------|
| `<leader>ha` | Normal | Add file to Harpoon |
| `<C-e>` | Normal | Toggle Harpoon menu (edits in it, e.g. `dd`, are kept) ⚠️ Conflicts with blink.cmp hide in Insert |
| `<leader>hj` | Normal | Navigate to file 1 |
| `<leader>hk` | Normal | Navigate to file 2 |
| `<leader>hl` | Normal | Navigate to file 3 |
| `<leader>hm` | Normal | Navigate to file 4 |

### Git (Gitsigns)
Gitsigns is sign-column only in this config: it draws `+`/`~`/`_`
markers (and `:Gitsigns setqflist` opens in Trouble), but **no hunk keymaps are configured**
(no `on_attach`). `]c`/`[c` remain Vim's built-in diff-mode jumps.
Staging/reset is done via `<leader>gs` (git status picker), diffview
or the CLI. This also means the `<leader>h*` namespace belongs solely
to Harpoon.

### Text Manipulation

#### Surround (nvim-surround - Default Keybindings)
| Key | Mode | Description |
|-----|------|-------------|
| `ys{motion}{char}` | Normal | Add surrounding |
| `yss{char}` | Normal | Surround line |
| `yS{motion}{char}` | Normal | Add surrounding on new line |
| `ySS{char}` | Normal | Surround line on new line |
| `ds{char}` | Normal | Delete surrounding |
| `cs{old}{new}` | Normal | Change surrounding |
| `cS{old}{new}` | Normal | Change surrounding, replacements on new lines |
| `S{char}` | Visual | Surround selection |
| `gS{char}` | Visual | Surround selection on new lines |
| `<C-g>s{char}` | Insert | Surround the cursor |
| `<C-g>S{char}` | Insert | Surround the cursor, on new lines |

#### Comments (built into Neovim since 0.10)
| Key | Mode | Description |
|-----|------|-------------|
| `gcc` | Normal | Toggle line comment |
| `gc{motion}` | Normal | Toggle comment over motion |
| `gc` | Visual | Toggle line comment |
| `gc` | Operator | Comment block textobject (`dgc`, `ygc`) |

#### TreeSitter
| Key | Mode | Description |
|-----|------|-------------|
| `<C-Space>` | Normal | Start selection at the node under the cursor |
| `<C-Space>` | Visual | Grow selection to the parent node |
| `<BS>` | Visual | Shrink selection back to the child node |
| `]m` | Normal/Visual | Next function start |
| `]]` | Normal/Visual | Next class start |
| `]M` | Normal/Visual | Next function end |
| `][` | Normal/Visual | Next class end |
| `[m` | Normal/Visual | Previous function start |
| `[[` | Normal/Visual | Previous class start |
| `[M` | Normal/Visual | Previous function end |
| `[]` | Normal/Visual | Previous class end |

#### Text Objects (TreeSitter & mini.ai)
| Key | Mode | Description |
|-----|------|-------------|
| `aa`/`ia` | Operator/Visual | Around/inside parameter |
| `af`/`if` | Operator/Visual | Around/inside function |
| `ac`/`ic` | Operator/Visual | Around/inside class |
| `ai`/`ii` | Operator/Visual | Around/inside conditional |
| `al`/`il` | Operator/Visual | Around/inside loop (mini.ai's "last" variants moved to `aL`/`iL`) |
| `at`/`it` | Operator/Visual | Around/inside HTML/XML tag (mini.ai built-in) |
| `a)`/`i)`, `a]`/`i]`, `a}`/`i}` | Operator/Visual | Around/inside brackets |
| `a'`/`i'`, `a"`/`i"` | Operator/Visual | Around/inside quotes |
| `an`/`in`, `aL`/`iL` | Operator/Visual | Next / last textobject of a kind, e.g. `cin)` changes inside the next parentheses (mini.ai) |
| `g[`/`g]` | Normal/Operator/Visual | Jump to the left/right edge of an "around" textobject, e.g. `g[(` (mini.ai) |

### Markdown (mkdnflow)
| Key | Mode | Description |
|-----|------|-------------|
| `<leader>p` | Normal/Visual | Create link from clipboard |
| `<CR>` | Normal/Visual | Follow/create link |
| `<CR>` | Insert | New list item / next table row, otherwise a normal Enter |
| `<S-CR>` | Insert | New line inside a table cell |
| `<BS>` | Normal | Go back |
| `<Del>` | Normal | Go forward |
| `<M-CR>` | Normal | Destroy link |
| `<M-CR>` | Insert | Previous row in table (context-specific) |
| `<Tab>` | Insert | Indent empty list item / next table cell / otherwise a normal Tab |
| `<S-Tab>` | Insert | Dedent empty list item / previous table cell |
| `<C-t>` / `<C-d>` | Insert | Indent / dedent a list item (Vim's own indent elsewhere) |
| `+` | Normal | Increase heading |
| `-` | Normal | Decrease heading |
| `]]` / `[[` | Normal | Next / previous heading |
| `][` / `[]` | Normal | Next / previous heading of the same level |
| `o` | Normal | New list item below |
| `O` | Normal | New list item above |
| `<C-Space>` | Normal/Visual | Toggle todo (replaces the TreeSitter selection in markdown buffers) |
| `<M-CR>` | Visual | Tag the selection as a span |
| `<F2>` | Normal | Move source |
| `zc` / `zo` / `za` | Normal | Close / open / toggle the section fold (treesitter folds markdown sections) |
| `<leader>nn` | Normal | Update numbering |
| `yaa` | Normal | Yank anchor link (`yap`, `yaw`, `ya(` ... stay Vim's) |
| `yfa` | Normal | Yank file anchor link |
| `<leader>ic`/`<leader>iC` | Normal | Insert column after/before |
| `<leader>ir`/`<leader>iR` | Normal | Insert row below/above |
| `<leader>id`/`<leader>iD` | Normal | Delete table row/column |
| `<leader>al`/`<leader>ar`/`<leader>ac`/`<leader>ax` | Normal | Align table column left/right/center/default |

`o`/`O`, Insert `<CR>`, `<Tab>`, `<C-t>` and `<C-d>` fall back to Vim's own
key outside a list or table. mkdnflow is patched to run that key right
away, so macros and `:normal` replay in the right order. `g+`/`g-` stay
Vim's undo-history jumps (mkdnflow's heading operators are off), and
`<leader>d*` stays DAP (mkdnflow's table-delete defaults moved to
`<leader>id`/`<leader>iD`).

### Utilities
| Key | Mode | Description |
|-----|------|-------------|
| `<C-s>` | Normal | Save file |
| `<C-d>` | Normal | Half page down (centered) |
| `<C-u>` | Normal | Half page up (centered) |
| `<Esc>` | Normal | Clear search highlight |
| `<leader>e` | Normal | Toggle file explorer (snacks.explorer) |
| `<leader>qq` | Normal | Quit all |
| `<leader>uh` | Normal | Toggle inlay hints (global, off by default) |
| `<leader>ut` | Normal | Toggle undo tree |
| `<leader>cp` | Normal | Toggle inline markdown render |
| `<leader>be` | Visual | Encode base64 |
| `<leader>bd` | Visual | Decode base64 |

### Snacks.nvim background features (no keymap)
- **`bigfile`** — Auto-disables treesitter & LSP on files > 1.5 MB so editing stays responsive on minified bundles, large logs, generated code.
- **`words`** — 100 ms debounced highlight of all occurrences of the word under the cursor (LSP document-highlight aware).
- **`quickfile`** — Renders the first visible buffer before plugins finish loading to make startup feel instant.
- **`notifier`** — Unified notification stack (3 s default timeout).

### Copy/Paste/Delete
| Key | Mode | Description |
|-----|------|-------------|
| `<leader>p` | Visual | Paste over the selection, keep the register (Vim's Visual `P`) ⚠️ Conflicts with mkdnflow |
| `<leader>y` | Normal/Visual | Copy to system clipboard |
| `<leader>Y` | Normal/Visual | Copy line to system clipboard |
| `<leader>D` | Normal/Visual | Delete to void register |

Every yank and delete reaches the system clipboard (`clipboard=unnamedplus`),
so `<leader>y` and `y` do the same; `<leader>D` deletes without touching the
clipboard.

### Visual Mode
| Key | Mode | Description |
|-----|------|-------------|
| `<` | Visual | Unindent and stay in visual mode |
| `>` | Visual | Indent and stay in visual mode |

### Potential Conflicts
⚠️ **Note**: Some keys mean different things depending on mode or filetype:
- `<C-e>`: Harpoon menu (Normal) vs blink.cmp hide (Insert)
- `<C-Space>`: blink.cmp complete (Insert) vs TreeSitter selection (Normal/Visual) vs mkdnflow todo (Normal/Visual in markdown)
- `<leader>p`: Paste over the selection (Visual) vs mkdnflow create link (Normal/Visual in markdown)
- `]]`/`[[`: TreeSitter class navigation vs mkdnflow heading navigation (markdown)
- `<Tab>`: Buffer navigation (Normal) vs blink.cmp / snippet placeholder jumps (Insert/Select) vs mkdnflow list/table `<Tab>` (Insert in markdown)
- `yfa`: mkdnflow's file anchor link in markdown, so there Vim's `yf` cannot target an `a`
- `gT`: type definition in buffers with an LSP client, instead of Vim's previous tab page (`gt` stays next tab page)

#### TreeSitter goto-motions — language support
`]m`/`[m`/`]M`/`[M` (function) and `]]`/`[[`/`][`/`[]` (class) use the
`@function.outer` and `@class.outer` captures from
`nvim-treesitter-textobjects` queries and its move module, so they take a
count (`3]m`), add a jumplist entry (`<C-o>` returns) and extend a Visual
selection. After an operator (`d]m`) the filetype plugin's or Vim's own
motion applies, which stays exclusive. They are mapped per buffer, only for
the captures the buffer's language has, and after the filetype plugin, so
they also win over the `]]`/`]m` maps of the python, rust, go, ruby and vim
ftplugins. Languages without the captures (e.g. lua has no classes, yaml,
json) keep Vim's built-in motions; markdown keeps mkdnflow's heading jumps.

## Plugins

### Bufferlines
- **bufferline** - Buffer line display with tabs and diagnostics integration

### Colorschemes
- **base16-noctalia** - Dynamic base16 theming driven by noctalia's matugen palette. On every wallpaper change noctalia regenerates `~/.config/nvim/lua/matugen.lua` from `matugen-template.lua` and sends `SIGUSR1` to running nvim processes; our handler re-applies base16 colors the way a real colorscheme does (`hi clear`, palette, `ColorScheme` event, so bufferline, dropbar, gitsigns, render-markdown, todo-comments, which-key etc. re-derive their colors from the new palette), restores terminal transparency (incl. the WinBar row dropbar renders into), rebuilds the lualine theme, and re-links plugin highlights (BufferLine, Trouble, WhichKey). Falls back to a hardcoded warm palette when `matugen.lua` is absent, so the flake remains portable (servers, CI). Ships a real `colors/base16-noctalia.lua`, so `:colorscheme base16-noctalia` (and cancelling the `<leader>uC` preview) re-applies the theme. See "Theming setup" above.

### Completion
- **blink.cmp** - Rust-backed completion engine (replaces nvim-cmp). Sources: LSP, path, snippets, buffer. Built-in fuzzy matcher, cmdline completion, ghost text, kind icons. Snippets expand with Neovim's own `vim.snippet` (blink's default preset), no LuaSnip.
- **friendly-snippets** - VSCode-style snippet collection, loaded by blink from the runtimepath.
- **schemastore** - JSON/YAML schema validation.

### DAP (Debug Adapter Protocol)
- **dap** - Debug adapter protocol with breakpoint signs + dap-ui + dap-virtual-text. Python via nvim-dap-python, Java attach via jdtls + the java-debug bundle (see "Debugging (DAP)" above).

### Git Integration
- **gitsigns** - Git status signs in the gutter (display only, no keymaps).
- **diffview** - Git diff viewer. Uses the actively maintained drop-in
  fork `dlyongemallo/diffview-plus.nvim` (upstream sindrets is
  unmaintained since 2024-08), packaged in nixpkgs as
  `diffview-plus-nvim` (tagged releases).

### Languages
- **treesitter** - Native Neovim 0.12 treesitter: highlighting via `vim.treesitter.start`, folding via `vim.treesitter.foldexpr`. `nvim-treesitter` (main branch) only supplies the pre-built parsers (all grammars from nixpkgs), the queries and its filetype -> parser registrations (`gitconfig`, `sshconfig`, `tex`, `svg`, `typescriptreact`, ...); its `:TSInstall`/`:TSUpdate` commands are disabled, parsers come from Nix only. Incremental selection (`<C-Space>`/`<BS>`) uses Neovim's built-in node selection; goto-motions (`]m/[m/]]/[[/]M/[M/][/[]`) come from nvim-treesitter-textobjects' move module, mapped per buffer. Textobjects handled by `mini.ai` with treesitter specs.
- **treesitter-context** - Sticky function/class context at top of window.
- **nvim-ts-autotag** - Auto-close and auto-rename HTML/JSX tags.
- **mkdnflow** - Markdown workflow (links, headings, lists, tables). Markdown buffers wrap long lines at word boundaries.
- **render-markdown** - Inline rendering (icons, colored headings, bullets, checkboxes, code blocks). Toggle with `<leader>cp`. LaTeX math stays as written (its converters utftex/latex2text are not installed). Replaces the Node.js-based markdown-preview.nvim.

### LSP
- **lazydev** - Teaches lua_ls the Neovim runtime and the plugins a Lua file requires (`vim.api.*` completion, signatures, type checks when editing Neovim Lua). Types come from the plain `neovim-unwrapped` runtime, since the runtime nvim uses is byte-compiled. Also a blink.cmp source for module names in `require("...")`.
- **OpenAPI** - YAML/JSON files with a top-level `openapi:` / `swagger:` key get the filetypes `yaml.openapi` / `json.openapi`, so the **vacuum** linter attaches next to yamlls/jsonls (SchemaStore validation stays).
- **lsp** - 24 language servers via vim.lsp.config-backed nixvim wrapper. TypeScript via **vtsls** (VSCode language service wrapper, successor to ts_ls), Python via **basedpyright** + ruff. Kotlin still uses fwcd's kotlin-language-server until JetBrains' official kotlin-lsp is packaged in nixpkgs. Inlay hints are off by default (`<leader>uh`). Diagnostics show their message at the end of the line (virtual text), sorted by severity, with Nerd Font signs, as in the LazyVim port. marksman's diagnostics are dropped (its "broken link" reports are wrong on cold start), completion/references/hover stay. rust-analyzer uses `cargo`/`rustc` and gopls uses `go` from the host or the project's devshell (no bundled toolchain that would shadow a pinned one).
- **conform-nvim** - Formatters: `prettierd` (JS/TS/JSON/YAML/HTML/CSS/Markdown), `nixfmt`, `rustfmt`, `ruff_format` + `ruff_organize_imports` (Python), `shfmt` (sh/bash/zsh), `taplo` (toml), `stylua` (lua). All binaries ship with the flake via `extraPackages`. Languages without a conform formatter (Go, C/C++, Java, Kotlin, Zig, XML) fall back to their LSP. Format-on-save is **off by default**; enable it per session with `:FormatToggle` / `<leader>uf` (global master switch). `:FormatToggle!` / `<leader>uF` flips the current buffer's effective state and overrides the global switch in both directions. Manual formatting stays on `<leader>cf`.
- **trouble** - Diagnostics/quickfix panel.
- **fidget** - LSP progress toast notifications.

### UI (snacks-centric)
- **snacks** - Unified QoL bundle: `dashboard`, `picker`, `explorer` (right sidebar, width 50, follow-file, watch), `indent`, `notifier`, `input`, `quickfile`, `words`, `bigfile` (auto-degrade > 1.5 MB). Replaces alpha.nvim, telescope, nvim-tree, indent-blankline, noice, dressing.
- **dropbar** - Winbar breadcrumb navigation (replaces the archived barbecue.nvim; no nvim-navic dependency).

### Statusline
- **lualine** - Global statusline with matugen-derived theme, `█` section and `|` component separators.

### Utilities
- **grug-far** - Project-wide search and replace with live preview (ripgrep), `<leader>sr`.
- **harpoon** - Quick file pinning/switching.
- **mini.nvim** - Bundle of small modules (commenting is Neovim's built-in `gc`):
  - `mini.pairs` — auto-pairs (replaces nvim-autopairs)
  - `mini.icons` — icon provider (replaces nvim-web-devicons; declarative `mockDevIcons = true` shim keeps third-party plugins happy)
  - `mini.ai` — treesitter-backed custom textobjects (af/if, ac/ic, aa/ia, ai/ii, al/il) plus its built-ins (brackets, quotes, `it`/`at` tags)
- **nvim-surround** - Surround/delete/change brackets & quotes.
- **todo-comments**, **undotree**, **colorizer** (catgoose fork, actively maintained; colour codes only, no CSS colour names), **b64** (built on `vim.base64`) - Specialized utilities.
- **which-key** - Discoverable keybinding help.
- **plenary** - Shared Lua utilities (transitive dep of multiple plugins).

### Performance
- Lua is byte-compiled at build time (`performance.byteCompileLua`) and `vim.loader` caches module lookups.
- diffview (on `:Diffview*`), render-markdown (markdown buffers or `:RenderMarkdown`) and harpoon (its keys) are lazy-loaded through lz.n. Only plugins that no other plugin `require()`s are lazy, since a not yet loaded plugin is invisible to `require()`.
- Startup (headless, hyperfine, Dec 2026): about 98 ms without a file, 135 ms with a Lua file, 162 ms with a markdown file; `NVIM STARTED` after about 75 ms.
- The snacks picker keeps frecency and history in SQLite (`picker.db.sqlite3_path`).
- The Python and Ruby provider hosts are off (`withPython3`/`withRuby`): no plugin here is a remote plugin.
