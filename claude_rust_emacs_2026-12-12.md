# Claude handoff: Rust development in Emacs

Date: 2026-12-12

## Goal

Add Rust editing to Emacs using the eglot, corfu and flymake setup already used
for Python.

## Status

- The changes are in place but not committed.
- `rust-analyzer` 1.96.0, `rust-src` and the tree-sitter Rust grammar are
  installed on this machine.
- Tested in batch Emacs 31.1 with a throwaway cargo project, loading only the
  eglot block from `setup-small.el` and all of `setup-rust.el`: eglot connects to
  rust-analyzer, clippy warnings appear in flymake, formatting works, and
  `rust-cargo` runs `cargo run`.
- Not yet tested: the full `emacs_init.el`, or an interactive Emacs session.

To load the changes, restart Emacs and open a `.rs` file inside a cargo project.
`[eglot:...]` in the mode line means rust-analyzer is connected.

## What changed

### `elisp/config/setup-rust.el` (new)

- Opens `.rs` files in the built-in `rust-ts-mode` and starts eglot.
- Sets the source for the Rust grammar, `tree-sitter-rust` v0.23.2.
- Defines `rust-cargo`, which prompts for a cargo command and runs it from the
  nearest directory with a `Cargo.toml`.
- Binds `C-c f` and `C-c C-c` in Rust buffers.

### `elisp/config/setup-small.el`

Added `:rust-analyzer (:check (:command "clippy"))` to
`eglot-workspace-configuration`, so diagnostics come from clippy instead of
`cargo check`.

This variable holds the settings for every language server. Add new servers to
the same list: a second `setq-default` elsewhere would drop the `:json` setting
and turn off JSON validation.

### `emacs_init.el`

Loads `setup-rust.el` after `setup-ruff.el`.

## Usage

| Key | Action |
|---|---|
| `C-c C-c` | Run a cargo command (default `run`) |
| `C-c f` | Format the buffer with rustfmt |
| `C-c a` | Code actions |
| `C-c r` | Rename |
| `C-c d` | List diagnostics |
| `M-n` / `M-p` | Next / previous diagnostic |
| `M-.` / `M-?` | Go to definition / find references |

The first two are new. The rest already worked in other eglot buffers. Compiler
errors in the compilation buffer are links to the source.

## Setting up another machine

1. Install Rust with rustup, then:

   ```sh
   rustup component add rust-analyzer rust-src
   ```

   `~/.cargo/bin/rust-analyzer` exists even without the component, but fails with
   "Unknown binary".
2. In Emacs, run `M-x treesit-install-language-grammar RET rust RET`.

## Why not rustic

`rustic` was considered first. Eglot, corfu and flymake were already configured,
and Emacs 31 includes `rust-ts-mode` and recognizes rustc errors, so it would
mostly have duplicated the existing setup.

## Next steps

- `setup-ruff.el` is untracked, but the committed `emacs_init.el` loads it, so a
  fresh clone fails at startup. Commit it with the Rust changes:

  ```sh
  git add elisp/config/setup-ruff.el elisp/config/setup-rust.el \
          elisp/config/setup-small.el emacs_init.el \
          claude_rust_emacs_2026-12-12.md
  git commit -m "add rust setup, track setup-ruff.el"
  ```

- Optional: set `corfu-auto` to `t` for completion as you type. The installed
  corfu is 0.36; melpa-stable has 2.16.
- Optional: add `dape` for debugging. It can use the `lldb-dap` in
  `/Library/Developer/CommandLineTools/usr/bin`.
