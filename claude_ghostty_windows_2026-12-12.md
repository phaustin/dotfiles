# Claude handoff: distinguishable Ghostty windows

Date: 2026-12-12

## Goal

Make Ghostty windows for different tasks easy to tell apart, using a background
tint and a fixed title for each window.

## Status

- The changes are in place but not committed.
- Tested in zsh: `task` colors, titles and bad-argument handling, automatic
  coloring on `cd`, and no effect when `TERM_PROGRAM` is not `ghostty`.
- `ghostty +validate-config` passes (Ghostty 1.4.0).
- Not yet checked by eye in a real Ghostty window.

To load the changes, press `Cmd+Shift+,` in Ghostty to reload its config, then
open a new window. Windows that were already open keep their old behavior.

## What changed

### `dot_zshrc` (linked from `~/.zshrc`)

Both blocks run only when `TERM_PROGRAM` is `ghostty`, so Emacs shells and other
terminals are unaffected.

1. Before oh-my-zsh is sourced:
   - `DISABLE_AUTO_TITLE=true` stops oh-my-zsh from setting titles.
   - `CLAUDE_CODE_DISABLE_TERMINAL_TITLE=1` stops Claude Code from setting them.
2. After the prompt setup:
   - `task` sets the window's background color and title.
   - `__task_auto` picks a color from the current directory. It runs at shell
     startup and on every `cd` (a `chpwd` hook).

### `~/.config/ghostty/config.ghostty` (not in this repo)

Added this line, which stops Ghostty's shell integration from resetting the title
at each prompt:

```
shell-integration-features = no-title
```

There is a second Ghostty config at
`~/Library/Application Support/com.mitchellh.ghostty/config.ghostty`. It sets
`macos-option-as-alt` and was not changed. Ghostty loads both files.

## Usage

```zsh
task blue e440 clouds      # red, green, blue, purple, amber
task '#102a2a' my title    # any hex color; keep the quotes
task off                   # default background, directory as title
```

- With no title given, the current directory is used.
- A color set by hand lasts until the next `cd`, when `__task_auto` replaces it.
- The tints assume a dark theme.

## Adding a project

Only `~/repos/e440_clouds` has a color so far (blue). Directories that match no
project get `task off`. To add one, put a line above the `*)` line in
`__task_auto`:

```zsh
"$HOME"/repos/dotfiles/*) task purple dotfiles ;;
```

The pattern also matches the project's top directory, because a `/` is appended
to `$PWD` before matching.

## How it works

`task` prints terminal escape sequences: OSC 11 sets the background, OSC 111
resets it, and OSC 2 sets the title.

## Next steps

- Open a new window in `~/repos/e440_clouds` and confirm that it is blue and
  titled "e440 clouds".
- Add lines to `__task_auto` for other projects.
- Commit `dot_zshrc` and this file. `dot_zprofile` and `emacs_init.el` already had
  unrelated uncommitted edits, so stage files by name.
- Optional: track `config.ghostty` in this repo. A new machine needs its
  `no-title` line for the titles to stick.

## Undoing it

Remove the two `TERM_PROGRAM == ghostty` blocks from `dot_zshrc` and the
`shell-integration-features` line from `config.ghostty`, then open a new window.
