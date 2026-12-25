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

## spelling
the language (English or Italian) is detected when a file is opened and at every save. LanguageTool checks the English grammar offline, with the `ltex-ls-plus` server.
- `spell/words.utf-8.add`: words added with `zg` or `<M-a>`, valid in both languages
- `spell/en.utf-8.add`: English only, marks the lowercase `i` as wrong
- `spell/it.utf-8.spl`: built from the [LibreOffice dictionary](https://github.com/LibreOffice/dictionaries/tree/master/it_IT). To update it (about 2 minutes):
```bash
cd "$(mktemp -d)"
curl -fLO https://raw.githubusercontent.com/LibreOffice/dictionaries/master/it_IT/it_IT.aff
curl -fLO https://raw.githubusercontent.com/LibreOffice/dictionaries/master/it_IT/it_IT.dic
nvim --headless -u NONE -c "mkspell! $HOME/.config/nvim/spell/it it_IT" -c qa
```

`ltex-ls-plus` is not packaged for Void. To install or update it (306 MB, Java included), set the version of the [latest release](https://github.com/ltex-plus/ltex-ls-plus/releases) and compare the checksum with the one on that page:
```bash
v=19.0.0
cd "$(mktemp -d)"
curl -fLO https://github.com/ltex-plus/ltex-ls-plus/releases/download/$v/ltex-ls-plus-$v-linux-x64.tar.gz
sha256sum ltex-ls-plus-$v-linux-x64.tar.gz
mkdir -p ~/.local/opt ~/.local/bin
tar -xzf ltex-ls-plus-$v-linux-x64.tar.gz -C ~/.local/opt
ln -sfn ~/.local/opt/ltex-ls-plus-$v/bin/ltex-ls-plus ~/.local/bin/ltex-ls-plus
```

---

## useful commands
- **update plugins**: `:lua vim.pack.update()`
- **check LSP info**: `:LspInfo`
- **debug config**: `:checkhealth`
---

## see also
[neovim github release page](https://github.com/neovim/neovim/releases)

---
