<div align="center">

# init.lua

**A Neovim config that aims for everything Emacs does, with Vim's speed.**

Org-mode · magit · AUCTeX · compile-mode · DocView · notebooks · 17 languages · ~150 ms startup

[![Forked from ThePrimeagen/init.lua](https://img.shields.io/badge/forked%20from-ThePrimeagen%2Finit.lua-8A2BE2?style=for-the-badge&logo=github)](https://github.com/ThePrimeagen/init.lua)

[![Neovim 0.11+](https://img.shields.io/badge/Neovim-0.11%2B-57A143?logo=neovim&logoColor=white)](https://neovim.io)
[![lazy.nvim](https://img.shields.io/badge/plugins-lazy.nvim-2E7DE9)](https://github.com/folke/lazy.nvim)
[![License: MIT (own changes)](https://img.shields.io/badge/license-MIT%20(own%20changes)-blue)](./LICENSE)

</div>

> [!IMPORTANT]
> **This config is built on [ThePrimeagen's init.lua](https://github.com/ThePrimeagen/init.lua).**
> The layout, the core keymaps and the editing feel are his. Everything
> Emacs-like was added on top. See [What comes from Prime](#-what-comes-from-prime)
> for exactly which parts are his.

---

## Contents

- [What comes from Prime](#-what-comes-from-prime)
- [Install](#install)
- [Features](#features)
  - [Languages](#languages)
  - [Emacs equivalents](#emacs-equivalents)
  - [Task runner](#task-runner)
  - [Notebooks](#notebooks)
  - [Documents and preview](#documents-and-preview)
  - [Themes](#themes)
  - [Everything else](#everything-else)
- [Layout](#layout)
- [Requirements](#requirements)
- [Known limits](#known-limits)
- [Credits](#credits)
- [License](#license)

---

## 💜 What comes from Prime

The base of this config is
[ThePrimeagen/init.lua](https://github.com/ThePrimeagen/init.lua). If a key
feels fast and obvious, it's probably his.

| From ThePrimeagen | Where it lives here |
|---|---|
| The `set.lua` / `remap.lua` / `lazy/` one-plugin-per-file layout | `lua/pen-pal/` |
| Project view `<leader>pv`, find files `<leader>pf`, grep `<leader>ps` | `remap.lua`, `lazy/telescope.lua` |
| Move lines in visual mode `J` / `K` | `remap.lua` |
| Join lines without moving the cursor `J` | `remap.lua` |
| Centred `<C-d>` / `<C-u>` and `n` / `N` | `remap.lua` |
| System clipboard yank `<leader>y`, paste without losing the register `<leader>p` | `remap.lua` |
| Replace word under cursor everywhere `<leader>s` | `remap.lua` |
| Quickfix / location list stepping `<C-k>` `<C-j>` `<leader>k` `<leader>j` | `remap.lua` |
| tmux-sessionizer `<C-f>` | `remap.lua` |
| Go `if err != nil` snippets | `remap.lua` |
| Harpoon | `lazy/harpoon.lua` |
| [refactoring.nvim](https://github.com/ThePrimeagen/refactoring.nvim): extract/inline function and variable, debug prints (`<leader>r…`) | `lazy/refactoring.lua` |
| `ColorMyPencils()` and rose-pine as the default theme | `lazy/colors.lua` |

> [!TIP]
> New to these keys? Prime explains most of them in his videos on
> [YouTube](https://www.youtube.com/@ThePrimeagen). His repo is the best place
> to see the original, unmodified setup.

Everything below this point was added on top of that base.

---

## Install

> [!WARNING]
> This replaces your current Neovim config. Back it up first.

```sh
mv ~/.config/nvim ~/.config/nvim.bak            # back up your config
mv ~/.local/share/nvim ~/.local/share/nvim.bak  # and plugin data

git clone https://github.com/pen-pal/init.lua ~/.config/nvim
nvim
```

On first start lazy.nvim installs the plugins and Mason installs the language
servers, formatters and debuggers. Give it a minute, then restart. Some
features need tools from outside Mason, listed under
[Requirements](#requirements).

Leader is `Space` and localleader is `\`. Every key is in
[KEYMAPS.md](./KEYMAPS.md).

---

## Features

### Languages

Language servers are installed by Mason and configured with the native
`vim.lsp.config` API. Each language below also has a tree-sitter parser.

| Language | LSP | Format | Test | Debug |
|---|---|---|---|---|
| Go | gopls, golangci-lint | gofmt | neotest-golang | delve |
| Rust | rust-analyzer | rustfmt | neotest-rust | codelldb |
| Python | pyright, ruff | ruff | neotest-python | debugpy |
| Ruby | ruby-lsp | LSP | neotest-rspec | |
| Java | jdtls | | | |
| TypeScript / Angular | vtsls, angularls, tailwindcss | prettier | | |
| OCaml | ocamllsp | ocamlformat | | |
| Lua | lua_ls, lazydev | stylua | plenary | |
| C / C++ | clangd | clang-format | | |
| LaTeX | texlab, vimtex | latexindent | | |
| Terraform / OpenTofu | terraformls or tofu_ls, tflint | tofu fmt | | |
| Helm | helm_ls | | | |
| YAML / JSON | yamlls, jsonls + SchemaStore | LSP | | |
| TOML | taplo | taplo | | |
| Shell | bashls, shellcheck | shfmt | | |
| CSS / SCSS | cssls | LSP | | |
| Markdown | markdown-oxide | | | |

Also highlighted: SQL, Makefile, Dockerfile, CSV, XML, Zig, diff, regex.

> [!NOTE]
> - **Format on save is on.** `:FormatToggle` turns it off.
> - **Terraform vs OpenTofu:** both use the same filetype. A project gets
>   `tofu_ls` if it has `*.tofu` files, a `.tofu` marker,
>   `terraform.tofu.lock.hcl` or an `encryption {}` block, and `terraformls`
>   otherwise.
> - **Helm:** files under `templates/` in a chart are detected as `helm`, and
>   `values*.yaml` next to `Chart.yaml` as `yaml.helm-values`. yamlls stays off
>   chart files.

### Emacs equivalents

| Emacs | Here | Key |
|---|---|---|
| `M-x` | Telescope commands | `M-x`, `<leader>px` |
| magit, ediff | neogit, diffview, fugitive | |
| org-mode, agenda, capture, roam | nvim-orgmode, org-roam.nvim | `<leader>oa`, `<leader>oc`, `<leader>R` |
| org-babel, org-export | Emacs running in the background, no window | `<leader>oeb`, `<leader>oex`, `<leader>oe{h,p,m}` |
| compile, recompile | compile-mode.nvim | `<leader>cc`, `<leader>cr` |
| narrow-to-region | NrrwRgn | visual `<leader>zn` |
| dired, TRAMP | oil.nvim (`oil-ssh://host/path`) | `-` |
| AUCTeX, preview-latex | vimtex, Skim with SyncTeX, inline math | `\ll`, `\lv` |
| DocView | snacks.image (images, PDFs, video thumbnails) | open the file |
| csv-mode | csvview.nvim | automatic |
| undo-tree, which-key, avy | undotree, which-key, flash | `<leader>u`, `s` |

### Task runner

`<leader>ct` (or `:Tasks`) lists every runnable task in the current project.
Pick one and it runs in the compile window, where you can jump to errors.
`<leader>cr` runs the last one again.

| Source | What gets listed |
|---|---|
| `Makefile` | all targets |
| `Taskfile.yml` | all tasks, with descriptions |
| `package.json` | all scripts |
| `justfile` | all recipes |
| `Cargo.toml` | build, run, test, check, clippy |
| `go.mod` | build, test, vet |

### Notebooks

`.ipynb` files open as Python with `# %%` cell markers. Saving writes back to
the notebook and keeps existing cell outputs. Cells in any Python file can run
in a REPL split, which uses the project's `.venv` when there is one.

| Key | Action |
|---|---|
| `\r` / `\a` | Run cell / whole file |
| `\j` / `\k` | Next / previous cell |
| `\c` | New cell below |
| `\t` | Show or hide the REPL |

### Documents and preview

| Key | Action |
|---|---|
| `<leader>vp` | Preview the file in a split. On `.tex`, a live preview that refreshes on every build |
| `<leader>vo` | Open in the native app (browser, Preview, Skim) |
| `<leader>Pp` / `Ph` / `Pd` | Export with pandoc to PDF / HTML / docx |
| `<leader>mp` | Live markdown preview in the browser |

Opening an image or PDF shows it rendered in the buffer. `.docx`, `.pptx` and
`.xlsx` open as read-only text, and the file on disk is never written.

### Themes

`<leader>Ut` opens a theme picker with live preview, and `<leader>Ub` switches
between dark and light. Your choice is saved across restarts.

Installed: rose-pine (Prime's default), tokyonight, catppuccin, kanagawa,
nightfox, gruvbox.

### Everything else

| Area | Plugins |
|---|---|
| Navigation | telescope + fzf-native, harpoon, flash, aerial, nvim-tree, project.nvim |
| Editing | nvim-surround, autopairs, mini.nvim, visual-multi, spectre, LuaSnip + friendly-snippets |
| Diagnostics | trouble, nvim-lint, todo-comments, vim-illuminate |
| Tools | toggleterm, dadbod-ui (databases), kulala (HTTP requests) |
| Notes | obsidian.nvim, render-markdown |
| UI | lualine, bufferline, alpha, noice, barbecue, indent-blankline, colorizer |

---

## Layout

```
init.lua               entry point; puts the JDK and opam on PATH
lua/pen-pal/
├── init.lua           autocmds, filetype rules, LSP keymaps, theme picker
├── set.lua            options                       ← Prime's layout
├── remap.lua          core keymaps                  ← mostly Prime's
├── lazy_init.lua      bootstraps lazy.nvim
├── lazy/              one file per plugin           ← Prime's layout
├── preview.lua        in-editor preview, live LaTeX
├── pandoc.lua         pandoc export, Office file reader
├── tasks.lua          project task list
├── jupyter.lua        notebook open/save, REPL cells
├── diagnostics.lua    diagnostic signs and toggles
└── ux.lua             prose settings, cursor restore, small polish
bin/                   tools put first on nvim's PATH (curl, pandoc, tree-sitter)
```

---

## Requirements

Developed on macOS with Neovim 0.12. Neovim **0.11 or newer** is required.

**Core**

- `git`, `make`, a C compiler and the `tree-sitter` CLI
- `ripgrep` and `fd`
- A [Nerd Font](https://www.nerdfonts.com)
- For images and PDFs inside the editor: a terminal with the kitty graphics
  protocol (Ghostty, kitty, WezTerm). Inside tmux, set `allow-passthrough on`.

<details>
<summary><b>Optional tools</b>, installed outside Mason (click to expand)</summary>

| Tool | Used for | Install |
|---|---|---|
| MacTeX, Skim | LaTeX compile and PDF viewer | `brew install --cask mactex skim` |
| pandoc | Exports, Office reader | `brew install pandoc` |
| ghostscript, imagemagick, chafa, poppler, ffmpegthumbnailer | Previews | `brew install ghostscript imagemagick chafa poppler ffmpegthumbnailer` |
| jupytext | Notebooks | `uv tool install jupytext` |
| openjdk | Java | `brew install openjdk` (found automatically) |
| opam, ocaml-lsp-server, ocamlformat | OCaml | `brew install opam`, then `opam install ocaml-lsp-server ocamlformat` |
| cargo-nextest | Rust tests | `brew install cargo-nextest` |
| go-task | Taskfiles | `brew install go-task` |
| opentofu | `tofu fmt` | `brew install opentofu` |
| Emacs | org-babel and org export only | `brew install emacs-plus` |

Everything works without Emacs except the `<leader>oe*` keys.

</details>

> [!TIP]
> **Click in the PDF to jump to the source.** In Skim → Settings → Sync, set
> the command to `nvim` and the arguments to
> `--headless -c "VimtexInverseSearch %line '%file'"`.

---

## Known limits

> [!CAUTION]
> - ocaml-lsp-server 1.26.1 does not build against stdune 3.25. Install it with
>   `opam install ocaml-lsp-server "stdune<3.25.0"`.
> - Notebook plots open in a separate window, not inline. Only Python
>   notebooks are supported.
> - Org babel runs each block in a fresh process, so `:session` doesn't work.
> - The live LaTeX preview jumps back to page 1 on each rebuild.

---

## Credits

<table>
<tr>
<td width="96" align="center">
<a href="https://github.com/ThePrimeagen"><img src="https://github.com/ThePrimeagen.png" width="80" alt="ThePrimeagen"></a>
</td>
<td>

**[ThePrimeagen](https://github.com/ThePrimeagen)**: this config started as
a fork of his [init.lua](https://github.com/ThePrimeagen/init.lua). The
layout, the core keymaps and the habits behind them are his. Thanks, Prime,
for sharing your config and for years of teaching people to get fast in Vim.

</td>
</tr>
</table>

Also thanks to the authors of [lazy.nvim](https://github.com/folke/lazy.nvim),
[nvim-orgmode](https://github.com/nvim-orgmode/orgmode),
[vimtex](https://github.com/lervag/vimtex),
[snacks.nvim](https://github.com/folke/snacks.nvim) and every other plugin in
`lua/pen-pal/lazy/`.

---

## License

My changes and additions are [MIT](./LICENSE). Code that comes from
ThePrimeagen/init.lua is his. His repository has no license, so the MIT grant
does not cover those parts. See [LICENSE](./LICENSE) for the exact wording.
