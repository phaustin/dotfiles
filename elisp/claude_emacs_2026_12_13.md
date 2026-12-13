# Emacs customizations — 2026-12-13

Changes made with Claude Code to get spell checking working, plus a cursor
colour change. Files touched:

- `emacs_init.el` (symlinked as `~/.emacs.d/init.el`)
- `elisp/config/setup-spell.el` (new)
- `elisp/config/setup-os.el`
- `aspell.en.pws` (moved here from `~/.aspell.en.pws`)

## Spell checking: flyspell + aspell

### Why it wasn't working

- The config pointed at `/opt/homebrew/bin/aspell`, which wasn't installed
  (only `ispell` was). Fixed by `brew install aspell`.
- `setup-os.el` had `(setq-default ispell-program-name "/usr/bin/ispell")`,
  a path that doesn't exist on macOS. When `init.el` was only partly
  re-evaluated, this caused
  `(file-missing "Searching for program" ... "/usr/bin/ispell")`.
  The line was removed.
- `(flyspell-mode +1)` at top level only turned flyspell on in whichever
  buffer was current at startup. Replaced with mode hooks.

### Where everything lives now

All spell-check setup is in `elisp/config/setup-spell.el`, loaded from the
`dot-files` list near the top of `emacs_init.el`. It contains:

- `ispell-program-name` set to `"aspell"` (found on `PATH`, so the same line
  works on Mac and Linux).
- `ispell-personal-dictionary` set to `~/repos/dotfiles/aspell.en.pws`.
  These two `ispell-*` variables are the only ispell references left:
  flyspell is built on ispell.el and reads them.
- Hooks: `flyspell-mode` in `text-mode` (covers markdown and org),
  `flyspell-prog-mode` in `prog-mode` (comments and strings only).
- The keys, the commands and the markdown math skipping described below.

All `ispell-word` / `ispell-buffer` usage was replaced with flyspell commands.

### Keys

| Key        | Command                                 | What it does                                   |
|------------|-----------------------------------------|------------------------------------------------|
| `F8`       | `flyspell-correct-word-before-point`    | Correction menu for the word at point          |
| `M-F8`     | `flyspell-check-next-highlighted-word`  | Jump to next misspelling and open the menu     |
| `S-F8`     | `my-flyspell-correct-all`               | Check buffer, then step through every misspelling |
| `C-M-F8`   | `flyspell-buffer`                       | Highlight misspellings only, no menus          |
| `C-S-F8`   | `flyspell-mode`                         | Toggle flyspell                                |
| `C-F8`     | `fill-paragraph`                        | Not spelling; stays in `emacs_init.el`         |

A duplicate `F8` binding later in `emacs_init.el` (to `ispell-word`, earlier
to `org-mode`) that overrode the first one was removed.

In the correction menu: **Save word** adds it to the shared dictionary,
**Accept (session)** ignores it until restart, **Accept (buffer)** adds a
`LocalWords:` line to the file. With `S-F8`, dismissing a menu skips the
word and `C-g` stops.

### Personal dictionary

- Moved `~/.aspell.en.pws` to `~/repos/dotfiles/aspell.en.pws` so Mac and
  Linux share one word list (commit it after adding words).
- `~/.aspell.en.pws` is now a symlink to it, so command-line `aspell` uses
  the same list. Unverified: whether command-line aspell keeps the symlink
  when it saves a word; Emacs writes to the repo file directly either way.
- `~/.aspell.en.prepl` (aspell's remembered replacements) was left in place.

### Skipping math in markdown

markdown-mode's flyspell predicate (`markdown-flyspell-check-word-p`) skips
code blocks, inline code and URLs but not math. `setup-spell.el` wraps it
with `my-markdown-flyspell-skip-math` (`advice-add :around`), which skips any
word inside `$...$` or `$$...$$`.

- It uses AUCTeX's `texmathp`, which scans the text for math delimiters.
  An earlier version checked for `markdown-math-face`, but font-lock
  runs lazily, so words were flagged before highlighting caught up
  (e.g. `dt` just after typing the closing `$`, or off-screen text during
  `flyspell-buffer`).
- When a word turns out to be in math, any existing flyspell highlight on it
  is removed.
- MyST ```` ```{math} ```` fences are already skipped as code blocks.
- Equation labels like `$$(first_law)` are outside the math and still
  checked (they're real words, so fine).
- Caveat: an odd number of `$` in a paragraph (a dollar amount, a `$` in
  inline code) can make texmathp treat the following text as math and skip
  it.

## Cursor colour

In `emacs_init.el`, just before `(load-theme 'modus-vivendi t)`:

```elisp
(setq modus-themes-common-palette-overrides '((cursor red)))
```

This makes the theme itself supply a red cursor (`#ff5f59`), so it survives
switching or reloading modus themes. It must come before `load-theme`.

## Setting up on Linux

1. Install aspell and an English dictionary (Debian/Ubuntu:
   `sudo apt install aspell aspell-en`).
2. Pull the dotfiles repo.
3. `ln -s ~/repos/dotfiles/aspell.en.pws ~/.aspell.en.pws`
4. Make sure AUCTeX is installed (for `texmathp`).

## Reloading without restarting

```
M-x load-file RET ~/repos/dotfiles/elisp/config/setup-spell.el RET
M-x ispell-kill-ispell RET
```

Then `C-M-F8` in open buffers to recheck and clear stale highlights.
