# Neovim Configuration

A personal Neovim setup that started as a fork of
[ThePrimeagen's init.lua](https://github.com/ThePrimeagen/init.lua) and is
built on [lazy.nvim](https://github.com/folke/lazy.nvim). The goal is
Emacs-level capability (org-mode, magit, AUCTeX, compile-mode,
DocView, notebooks) while keeping Vim's modal editing and a ~150 ms startup.

Leader is `Space`, localleader is `\`. Full key reference:
[KEYMAPS.md](./KEYMAPS.md).

## Features

### Languages

Language servers are installed by Mason and configured with the native
`vim.lsp.config` API. Each language below also has a tree-sitter parser.

| Language | LSP | Format | Test | Debug |
|---|---|---|---|---|
| Go | gopls, golangci-lint | gofmt | neotest-golang | delve |
| Rust | rust-analyzer | rustfmt | neotest-rust (cargo-nextest) | codelldb |
| Python | pyright, ruff | ruff | neotest-python | debugpy |
| Ruby | ruby-lsp | LSP | neotest-rspec | |
| Java | jdtls | | | |
| TypeScript / Angular | vtsls, angularls, tailwindcss | prettier | | |
| OCaml | ocamllsp (opam) | ocamlformat | | |
| Lua | lua_ls + lazydev | stylua | plenary | |
| C / C++ | clangd | clang-format | | |
| LaTeX | texlab + vimtex | latexindent | | |
| Terraform / OpenTofu | terraformls or tofu_ls, tflint | tofu fmt | | |
| Helm | helm_ls | | | |
| YAML / JSON | yamlls, jsonls + SchemaStore | LSP | | |
| TOML | taplo | taplo | | |
| Shell | bashls, shellcheck | shfmt | | |
| CSS / SCSS | cssls | LSP | | |
| Markdown | markdown-oxide | | | |

Also highlighted: SQL, Makefile, Dockerfile, CSV, XML, Zig, diff, regex.

Notes:

- Terraform and OpenTofu share a filetype. A project gets `tofu_ls` when it has
  `*.tofu` files, a `.tofu` marker, `terraform.tofu.lock.hcl` or an
  `encryption {}` block, and `terraformls` otherwise.
- Files under `templates/` in a Helm chart are detected as `helm`, and
  `values*.yaml` next to `Chart.yaml` as `yaml.helm-values`. yamlls stays off
  chart files.
- Format-on-save is on. `:FormatToggle` turns it off.

### Emacs equivalents

| Emacs | Here | Key |
|---|---|---|
| `M-x` | Telescope commands | `M-x`, `<leader>px` |
| magit / ediff | neogit, diffview, fugitive | |
| org-mode, agenda, capture, roam | nvim-orgmode, org-roam.nvim | `<leader>oa`, `<leader>oc`, `<leader>R` |
| org-babel, org-export | `emacs --batch` in the background (no window) | `<leader>oeb`, `<leader>oex`, `<leader>oe{h,p,m}` |
| compile / recompile | compile-mode.nvim | `<leader>cc`, `<leader>cr` |
| narrow-to-region | NrrwRgn | visual `<leader>zn` |
| dired / TRAMP | oil.nvim (`oil-ssh://host/path`) | `-` |
| AUCTeX + preview-latex | vimtex, Skim with SyncTeX, inline math | `\ll`, `\lv` |
| DocView | snacks.image (images, PDFs, video thumbnails) | open the file |
| csv-mode | csvview.nvim | automatic |
| undo-tree, which-key, avy | undotree, which-key, flash | `<leader>u`, `s` |

### Task runner

`<leader>ct` (or `:Tasks`) lists every runnable task for the current project
and runs the chosen one in the compile window, where errors can be jumped to:

- Makefile targets
- Taskfile tasks
- package.json scripts
- justfile recipes
- cargo build/run/test/check/clippy
- go build/test/vet

`<leader>cr` re-runs the last task.

### Notebooks

`.ipynb` files open as Python with `# %%` cell markers. Saving writes back
through jupytext and keeps existing cell outputs. Cells in any Python file run
in a REPL split, using the project's `.venv` when there is one:

| Key | Action |
|---|---|
| `\r` / `\a` | Run cell / whole file |
| `\j` / `\k` | Next / previous cell |
| `\c` | New cell below |
| `\t` | Show or hide the REPL |

### Documents and preview

- `<leader>vp` previews the current file in a split. On a `.tex` file it
  starts continuous compilation and refreshes the PDF on every build.
- `.docx`, `.pptx` and `.xlsx` open as read-only markdown (via pandoc). The file
  on disk is never written. `<leader>vo` opens the real document in its app.
- `<leader>Pp` / `<leader>Ph` / `<leader>Pd` export the buffer with pandoc to
  PDF / HTML / docx.
- `<leader>mp` gives a live markdown preview in the browser.

### Themes

`<leader>Ut` opens a theme picker with live preview. `<leader>Ub` switches
between dark and light. The choice is saved across restarts. Installed:
rose-pine, tokyonight, catppuccin, kanagawa, nightfox, gruvbox.

### Everything else

- **Navigation:** telescope with fzf-native, harpoon, flash, aerial outline,
  nvim-tree, project.nvim.
- **Editing:** nvim-surround, autopairs, mini.nvim, visual-multi, spectre,
  refactoring.nvim, LuaSnip with friendly-snippets.
- **Diagnostics:** trouble, nvim-lint, todo-comments, vim-illuminate.
- **Tools:** toggleterm, dadbod-ui (databases), kulala (HTTP requests).
- **Notes:** obsidian.nvim, render-markdown.
- **UI:** lualine, bufferline, alpha, noice, barbecue, indent-blankline,
  colorizer.

## Layout

```
init.lua                 entry point; puts the JDK and opam on PATH
lua/pen-pal/
  init.lua               autocmds, filetype rules, LSP keymaps, theme picker
  set.lua, remap.lua     options and core keymaps
  lazy_init.lua          bootstraps lazy.nvim
  lazy/                  one file per plugin spec
  preview.lua            in-editor preview, live LaTeX
  pandoc.lua             pandoc export, Office file reader
  tasks.lua              project task list
  jupyter.lua            notebook open/save, REPL cells
  diagnostics.lua        diagnostic signs and toggles
  ux.lua                 prose settings, cursor restore, small polish
bin/                     PATH shims put first on nvim's PATH (curl, pandoc, tree-sitter)
```

## Requirements

Developed on macOS with Neovim 0.12. Neovim 0.11 or newer is required for
`vim.lsp.config`.

Core:

- `git`, `make`, a C compiler, the `tree-sitter` CLI
- `ripgrep`, `fd`
- A Nerd Font
- A terminal with the kitty graphics protocol (Ghostty, kitty, WezTerm) for
  in-editor images and PDFs. Inside tmux, set `allow-passthrough on`.

Mason installs most language servers, formatters and debuggers on first start.
These come from elsewhere:

| Tool | Used for | Install |
|---|---|---|
| MacTeX, Skim | LaTeX compile and PDF viewer | `brew install --cask mactex skim` |
| pandoc | Exports, Office reader | `brew install pandoc` |
| ghostscript, imagemagick, chafa, poppler, ffmpegthumbnailer | Previews | `brew install ghostscript imagemagick chafa poppler ffmpegthumbnailer` |
| jupytext | Notebooks | `uv tool install jupytext` |
| openjdk | jdtls | `brew install openjdk` (keg-only; `init.lua` finds it) |
| opam, ocaml-lsp-server, ocamlformat | OCaml | `brew install opam`, then `opam install ocaml-lsp-server ocamlformat` |
| cargo-nextest | Rust tests | `brew install cargo-nextest` |
| go-task | Taskfiles | `brew install go-task` |
| opentofu | `tofu fmt` | `brew install opentofu` |
| Emacs | org-babel and org export only | `brew install emacs-plus` |

Everything works without Emacs except `<leader>oe*`.

For click-to-jump from Skim to Neovim, set Skim → Settings → Sync to command
`nvim`, arguments `--headless -c "VimtexInverseSearch %line '%file'"`.

## Known limits

- ocaml-lsp-server 1.26.1 does not build against stdune 3.25. Pin it with
  `opam install ocaml-lsp-server "stdune<3.25.0"`.
- Notebook plots open in a separate window, not inline. Only Python notebooks
  are supported.
- Org babel runs each block in a fresh process, so `:session` is not supported.
- The live LaTeX preview goes back to page 1 on each rebuild.

## Credits

This config grew out of
[ThePrimeagen/init.lua](https://github.com/ThePrimeagen/init.lua). The
foundation is his: the `set.lua` / `remap.lua` / `lazy/` layout, the core
keymaps (`<leader>pv`, `<leader>pf`, `<leader>ps`, `J`/`K` line moves,
`<leader>y`, `<leader>s`, the `<C-d>`/`<C-u>` centring), Harpoon, the
`ColorMyPencils` colour setup, tmux-sessionizer, and the Go error snippets.
Everything listed above under Features was added on top of that.

Thanks, Prime, for sharing your config and for years of teaching people to
get fast in Vim.

Also standing on the shoulders of the authors of
[lazy.nvim](https://github.com/folke/lazy.nvim),
[nvim-orgmode](https://github.com/nvim-orgmode/orgmode),
[vimtex](https://github.com/lervag/vimtex),
[snacks.nvim](https://github.com/folke/snacks.nvim) and every other plugin in
`lua/pen-pal/lazy/`.

## License

My changes and additions are [MIT](./LICENSE). Code that comes from
ThePrimeagen/init.lua is his and stays under his terms. That repository has
no license, so the MIT grant does not extend to those parts. See
[LICENSE](./LICENSE) for the exact scope.
