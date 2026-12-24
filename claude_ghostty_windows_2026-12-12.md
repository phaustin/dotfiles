# Claude handoff: distinguishable Ghostty windows

Date: 2026-12-12. Updated 2026-12-24: the color and title now follow the active
`pixi shell` instead of the current directory.

## Goal

Make Ghostty windows for different tasks easy to tell apart, using a background
tint and a fixed title for each window.

## Status

- Tested on 2026-12-24 with a real `pixi shell` in a simulated Ghostty terminal:
  new window, `cd`, entering and leaving the pixi shell, and colors set by hand.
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
   - `__task_show` picks the color and title for a pixi workspace. With no active
     workspace it runs `task off`.
   - `__task_auto` applies it at shell startup and on every `cd` (a `chpwd` hook).
   - `__task_check` runs before each prompt and applies it again if the active
     workspace has changed.
   - `__task_leave` runs when a shell exits, and puts back what the window showed
     before `pixi shell`.

### `~/.config/ghostty/config.ghostty` (not in this repo)

Added this line, which stops Ghostty's shell integration from resetting the title
at each prompt:

```
shell-integration-features = no-title
```

There is a second Ghostty config at
`~/Library/Application Support/com.mitchellh.ghostty/config.ghostty`. It sets
`macos-option-as-alt` and was not changed. Ghostty loads both files.

## What a window shows

| When | Background | Title |
|---|---|---|
| New window, or `cd` to any directory | default | current directory |
| `pixi shell` | blue | pixi workspace name |
| `cd` inside the pixi shell | blue | pixi workspace name |
| `exit` | default | current directory |

## Usage

```zsh
task blue e440 clouds      # red, green, blue, purple, amber
task '#102a2a' my title    # any hex color; keep the quotes
task off                   # default background, directory as title
```

- With no title given, the current directory is used.
- A color set by hand lasts until the next `cd`, or until you enter or leave a
  pixi shell.
- The tints assume a dark theme.

## Adding a project

Every pixi workspace is blue. To give one its own color or title, put a line above
the `*)` line in `__task_show`, using the workspace's name from its `pixi.toml` or
`pyproject.toml`:

```zsh
e440) task green 'e440 clouds' ;;
```

## How it works

`task` prints terminal escape sequences: OSC 11 sets the background, OSC 111
resets it, and OSC 2 sets the title.

The active workspace comes from `PIXI_PROJECT_NAME`. `pixi shell` sets it only after
the new shell has read `.zshrc`, which is why it is checked again at each prompt.

## Next steps

- Open a new window, run `pixi shell` in a project, and confirm that the window turns
  blue and gets the workspace name as its title.
- Add lines to `__task_show` for projects that need their own color.
- Optional: track `config.ghostty` in this repo. A new machine needs its
  `no-title` line for the titles to stick.

## Undoing it

Remove the two `TERM_PROGRAM == ghostty` blocks from `dot_zshrc` and the
`shell-integration-features` line from `config.ghostty`, then open a new window.
