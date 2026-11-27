# zsh setup

How the zsh config in this repo is laid out, and how to install it on a new Mac.

## Files

All live in `~/repos/dotfiles`. The first three are symlinked into `$HOME`.

| Repo file | Home path | When zsh reads it | What it does |
|---|---|---|---|
| `dot_zshenv` | `~/.zshenv` | Every zsh, scripts too | Rust: sources `~/.cargo/env` and sets `CARGO_HOME` and `RUSTUP_HOME`. Keep this file small. |
| `dot_zprofile` | `~/.zprofile` | Login shells (each new Ghostty or Terminal.app tab) | Homebrew `shellenv` (`/opt/homebrew`) and Docker Desktop's `~/.docker/bin` |
| `dot_zshrc` | `~/.zshrc` | Interactive shells | The main config (details below) |
| `dot_zsh_exports` | (sourced by `dot_zshrc`) | | Locale, `VISUAL=emacsclient`, directory-shortcut variables, a few aliases |
| `docker_aliases.sh` | (sourced by `dot_zshrc`) | | Docker aliases: `dps`, `dex`, `dcu`, `dcd`, `drmc`, and others |
| — | `~/.zshrc.local` | Sourced last by `dot_zshrc` | Secrets and settings for one machine only. **Not in the repo** (mode 600). |

## Inside `dot_zshrc`, in load order

1. **PATH**: adds `~/.pixi/bin`, `~/.local/bin`, `~/Applications/quarto/bin`,
   `~/.cargo/bin`, `~/.ana/bin`, Emacs.app's `bin`, and `/usr/local/bin`.
   `typeset -U` removes duplicates.
2. **`emacs` alias**: runs `/Applications/Emacs.app/Contents/MacOS/Emacs`.
3. **History**: `~/.zsh_history`, 50,000 entries, shared across sessions,
   duplicates skipped, commands that start with a space are not saved.
4. **Shell behaviour**: emacs keybindings, `#` comments allowed at the prompt,
   no beep, and ZLE turned off when `TERM=dumb` (Emacs `M-x shell`).
5. **oh-my-zsh**: `ZSH=~/.oh-my-zsh`, `ZSH_THEME=""` (so the custom prompt in
   step 9 is used), and `plugins=(git)`, which adds git aliases such as
   `gst`, `gco`, `gl`, `gp`. oh-my-zsh runs `compinit` itself.
6. **Completion**: matching ignores case, a menu you can move through,
   and pixi completions.
7. **Directory stack**: `pd` (pushd), `d` (dirs), `s N` (`pushd +N`), `dt N` (`popd +N`).
8. Sources `dot_zsh_exports` and `docker_aliases.sh`.
9. **Prompt**, on two lines:
   ```
   ~/repos/e440_clouds [dev] (pixi:clouds)
   %
   ```
   It shows the current directory, the git branch, and the pixi workspace
   (`~name` means a workspace you are in but haven't activated). When a
   non-base conda env is active, it shows that too. Inside Emacs it adds a
   `|Pr0mPT|` marker for dirtrack. To switch prompts: `dynp` (the default),
   `smallp`, `oldp`, `newp <text>`.
10. Sources `~/.zshrc.local` if it exists.

## Installing on a new Mac

macOS already uses zsh as the login shell, so `chsh` is not needed.

```zsh
# 1. Get the repo
git clone <dotfiles remote> ~/repos/dotfiles

# 2. Back up anything already there, then symlink
for f in zshenv zprofile zshrc; do
  [[ -e ~/.$f && ! -L ~/.$f ]] && mv ~/.$f ~/.$f.bak
  ln -sf ~/repos/dotfiles/dot_$f ~/.$f
done

# 3. Install oh-my-zsh. KEEP_ZSHRC=yes leaves the ~/.zshrc symlink alone.
KEEP_ZSHRC=yes RUNZSH=no CHSH=no sh -c \
  "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended

# 4. Machine-local secrets
touch ~/.zshrc.local && chmod 600 ~/.zshrc.local
#    then add: export BITLY_ACCESS_TOKEN=...   export GISTY_ACCESS_TOKEN=...

# 5. Start using it
exec zsh -l
```

**Important:** if you run the oh-my-zsh installer without `KEEP_ZSHRC=yes`, it
renames the `~/.zshrc` symlink to `~/.zshrc.pre-oh-my-zsh` and writes a fresh
`.zshrc`. Your dotfiles would then stop loading.

### Things the config expects to find

None of these is required. Missing pieces only cause small errors at startup.

- **Homebrew** at `/opt/homebrew` (Apple Silicon). Without it, `dot_zprofile` fails.
  On an Intel Mac, change the path to `/usr/local/bin/brew`.
- **Rust** (`rustup`): `dot_zshenv` sources `~/.cargo/env` only when that file
  exists, so machines without Rust start cleanly.
- **pixi**: its completions load only if `pixi` is installed.
- **Emacs.app** in `/Applications`, and **Docker Desktop**.
- `yq` and `sponge` (from moreutils) for the `sortenv` alias.

## Gotchas

- oh-my-zsh uses `fg`, `bg`, `reset_color`, and similar names for its color
  tables. Don't `export` variables with those names; `export fg=...` broke
  startup once and was removed (use `$ct` for that course-total folder).
- Put a new plugin in `plugins=(...)` in `dot_zshrc`. Settings placed after the
  oh-my-zsh block override its defaults.
- Keep API tokens in `~/.zshrc.local`, never in the repo.
