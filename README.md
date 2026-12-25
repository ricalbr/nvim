# <img src="https://upload.wikimedia.org/wikipedia/commons/3/3a/Neovim-mark.svg" alt="nvim" width="24"/> neovim config
configuration for neovim text editor.

## installation
install neovim, the tools and the language servers (Void Linux).
```bash
sudo xbps-install -S neovim git curl ripgrep wl-clipboard cargo tree-sitter-cli \
    clang-tools-extra lua-language-server pyright ruff tinymist typst \
    rust rust-analyzer texlab texlive-core pandoc zathura zathura-pdf-mupdf
```

clone this repository into the neovim configuration directory:
```bash
mkdir -p $HOME/.config/nvim
git clone https://www.github.com/ricalbr/nvim $HOME/.config/nvim
```
plugins and treesitter parsers are installed automatically at first start.

<!-- ## linters and formatters -->
<!-- there are no extra plugins: the language servers show the diagnostics and format the file at every save. -->
<!---->
<!-- | language | server | linter | formatter | project settings | -->
<!-- |---|---|---|---|---| -->
<!-- | python | `pyright`, `ruff` | `ruff` | `ruff` | `pyproject.toml`, `ruff.toml` | -->
<!-- | c, c++ | `clangd` | `clang-tidy` | `clang-format` | `.clang-tidy`, `.clang-format` | -->
<!-- | rust | `rust-analyzer` | `clippy` | `rustfmt` | `Cargo.toml`, `rustfmt.toml` | -->
<!-- | latex | `texlab` | syntax only | `latexindent` | `.latexmkrc` | -->
<!-- | typst | `tinymist` | `tinymist` | `typstyle` (built in) | | -->
<!-- | lua | `lua-language-server` | built in | built in | `.luarc.json`, `.editorconfig` | -->

- **save without formatting**: `:noautocmd w`
- **rust**: `rust` includes `clippy` and `rustfmt`. Open files inside a cargo project, `<Leader>rr` runs it with `cargo run`.
- **latex**: `texlive-core` includes `latexmk` and `latexindent`. `<Leader>rb` compiles, `<Leader>o` opens the PDF in zathura. `chktex` is not packaged for Void.

---

## useful commands
- **update plugins**: `:lua vim.pack.update()`
- **check LSP info**: `:LspInfo`
- **debug config**: `:checkhealth`
---

## see also
[neovim github release page](https://github.com/neovim/neovim/releases)

---
