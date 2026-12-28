# Session handoff: Windows setup (2026-12-28)

Setting up Emacs 31, PowerShell, git and noctty on Windows 11 from this repo's
`windows` branch. Section 1 is what exists now, section 2 rebuilds it on another
Windows PC, and section 3 is what is left to do.

This repo is public: keep tokens and other private details out of this file.

---

## 1. What was done

| Area | State |
|---|---|
| Emacs | 31.1 in `C:\Program Files\Emacs\emacs-31.1`, on the user PATH in place of 28.2. Loads `emacs_init.el` from this repo. |
| `emacs_init.el` | Windows only: skips opening `research`, `admin` and `teaching.org`, uses the default browser, finds `rg` on PATH. Mac and Linux behaviour is unchanged. |
| Org files | `~/gdrive` is a symbolic link to `G:\My Drive`, so `~/gdrive/org` works for `org-gtd`. |
| Spell check | `aspell` from MSYS2 in `C:\msys64`, not on PATH. `setup-spell.el` points to it on Windows only. |
| PowerShell | `dot_powershell_profile.ps1`: same prompt as `dot_zshrc`, plus `task` and the blue `pixi shell` window in noctty. `$PROFILE` only loads this file. |
| git | `~/.gitconfig` includes `dot_gitconfig`, then sets what differs on this PC. Pushes to GitHub use HTTPS and Git Credential Manager. |

### Worth knowing

- **Defender and Emacs:** Defender blocked `emacs-31.1-installer.exe`, downloaded from
  a mirror, as `Trojan:Win32/Kepavll!rfn`. The newer `emacs-31.1_1-installer.exe` from
  ftp.gnu.org passed the checksum, signature and Defender checks. Use that one.
- **`HOME` is not set on Windows** outside Git Bash, so Emacs uses `AppData\Roaming` as
  `~`. The loader files in 2.3 fix this inside Emacs only.
- **Don't set `HOME` in `early-init.el`:** Emacs would then load an old `~/.emacs`
  instead of `init.el`.
- **Install Emacs packages from PowerShell, not Git Bash.** Git Bash's `gpg` makes
  Emacs's package signature check fail. Without `gpg` on PATH, Emacs skips that check.
- **The PowerShell profile comes from whichever branch is checked out** in
  `~/repos/dotfiles`. On a branch without the file, new shells show a warning.

---

## 2. Setting up another Windows PC

Run the commands in PowerShell 7, as a normal user unless a step says otherwise.

### 2.1 Programs and repo

```powershell
winget install Git.Git
winget install Microsoft.PowerShell
winget install BurntSushi.ripgrep.MSVC
winget install prefix-dev.pixi
```

Install noctty as well. Open a new terminal, then:

```powershell
New-Item -ItemType Directory -Force "$HOME\repos" | Out-Null
git clone -b windows https://github.com/phaustin/dotfiles.git "$HOME\repos\dotfiles"
```

### 2.2 Emacs

1. From https://ftp.gnu.org/gnu/emacs/windows/emacs-31/ download
   `emacs-31.1_1-installer.exe` and `emacs-31.1_1-sha256sums.txt`.
2. Check that these show the same hash for the installer, then run it:

   ```powershell
   Get-FileHash emacs-31.1_1-installer.exe
   Get-Content emacs-31.1_1-sha256sums.txt
   ```

3. Add `C:\Program Files\Emacs\emacs-31.1\bin` to the user PATH: Start > "Edit
   environment variables for your account" > Path. Remove any older Emacs entry.

### 2.3 Emacs loader files

Replace `C:/Users/Phil` if the user name is different.

`%APPDATA%\.emacs.d\early-init.el`:

```elisp
;;; -*- lexical-binding: t; -*-
;; Used when HOME is not set (Start menu, PowerShell).  Packages are activated
;; before init.el runs, so their location has to be set here.
;; Don't set HOME here: Emacs would then load ~/.emacs instead of init.el.
(setq package-user-dir "C:/Users/Phil/.emacs.d/elpa")
```

`%APPDATA%\.emacs.d\init.el`:

```elisp
;;; -*- lexical-binding: t; -*-
;; Point ~ at the user profile (inside Emacs only), then load the real
;; configuration from the dotfiles repo.
(setenv "HOME" "C:/Users/Phil")
(setq abbreviated-home-dir nil)
(setq default-directory "~/")
(setq user-emacs-directory "~/.emacs.d/")
(setq user-init-file "C:/Users/Phil/repos/dotfiles/emacs_init.el")
(load user-init-file)
```

`C:\Users\Phil\.emacs.d\init.el`, for Emacs started from Git Bash. An old `~/.emacs`
takes priority over it, so rename that file if there is one:

```elisp
;;; -*- lexical-binding: t; -*-
;; The real configuration lives in the dotfiles repo.
(setq user-init-file "C:/Users/Phil/repos/dotfiles/emacs_init.el")
(load user-init-file)
```

### 2.4 Emacs packages

`emacs_init.el` stops at the first missing package, so install them before starting
Emacs normally. Save this as `install-packages.el`:

```elisp
;;; -*- lexical-binding: t; -*-
(setenv "HOME" "C:/Users/Phil")
(setq package-user-dir "C:/Users/Phil/.emacs.d/elpa")
(require 'package)
(add-to-list 'package-archives '("melpa-stable" . "https://stable.melpa.org/packages/"))
(package-initialize)
(package-refresh-contents)
(let (selected)
  (with-temp-buffer
    (insert-file-contents "C:/Users/Phil/repos/dotfiles/emacs_init.el")
    (re-search-forward "^ '(package-selected-packages")
    (setq selected (cadr (read (current-buffer)))))
  (dolist (p selected)
    (unless (package-installed-p p) (package-install p)))
  (message "Missing: %S" (seq-remove #'package-installed-p selected)))
```

Then run it. It takes a few minutes and should end with `Missing: nil`:

```powershell
emacs --batch -l install-packages.el
```

### 2.5 Google Drive link

Needs Google Drive for desktop, mounted as `G:`. In an **administrator** PowerShell:

```powershell
cmd /c mklink /D "C:\Users\Phil\gdrive" "G:\My Drive"
```

To remove it, use `cmd /c rmdir C:\Users\Phil\gdrive`. Don't use
`Remove-Item -Recurse`, which could delete files in the Drive.

### 2.6 PowerShell profile

Put this in the file named by `$PROFILE`:

```powershell
# The real profile lives in the dotfiles repo.
$dotfilesProfile = "$HOME\repos\dotfiles\dot_powershell_profile.ps1"
if (Test-Path $dotfilesProfile) { . $dotfilesProfile }
else { Write-Warning "Profile not found: $dotfilesProfile" }
```

Optional, to stop pixi adding its own prefix to the prompt:

```powershell
pixi config set --global shell.change-ps1 false
```

### 2.7 git

`~/.gitconfig`, with the right commit email filled in:

```ini
# Shared settings come from the dotfiles repo; settings for this PC follow.
[include]
	path = ~/repos/dotfiles/dot_gitconfig
[user]
	email = <commit email>
[core]
	editor = \"C:\\Users\\Phil\\AppData\\Local\\Programs\\Microsoft VS Code\\bin\\code\" --wait
	excludesfile = ~/repos/dotfiles/dot_gitignore
[credential "helperselector"]
	selected = manager
```

The first `git push` over HTTPS opens a browser window to sign in to GitHub.

### 2.8 Spell check

Emacs uses `aspell` from MSYS2. In PowerShell:

```powershell
winget install MSYS2.MSYS2
C:\msys64\usr\bin\bash.exe -lc "pacman -Sy --needed --noconfirm mingw-w64-ucrt-x86_64-aspell mingw-w64-ucrt-x86_64-aspell-en"
"teh cat" | C:\msys64\ucrt64\bin\aspell.exe -l en list
```

The last command should print `teh`. `setup-spell.el` uses the full path to
`aspell.exe`, so don't add `C:\msys64\ucrt64\bin` to PATH: MSYS2 compilers or Python
installed there could be picked up instead of the usual ones.

The default English dictionary flags accented words.

### 2.9 Check it

- Start Emacs from the Start menu. `C-h v user-init-file` should show
  `C:/Users/Phil/repos/dotfiles/emacs_init.el`.
- In a new noctty tab the prompt should look like
  `~/repos/dotfiles [windows] (pixi:~dotfiles)`, with `%` on the next line.
- `task green test` should turn the window green, and `task off` should reset it.

---

## 3. Left to do

- **noctty colors:** the escape codes were tested, but nobody has confirmed here that
  the window changes color.
- **Python in Emacs:** `setup-small.el` looks for `bin/ipython`, but conda on Windows
  puts it in `Scripts`. `ruff` was not on PATH either.
- **Rust in Emacs:** needs `rustup component add rust-analyzer rust-src`.
- **LaTeX viewer:** set to `xpdf`, which is not on PATH.
- **`emacsclient` from PowerShell:** may not find the running Emacs, because `HOME` is
  not set there. Not tested.
- **ssh:** when copying the Unix `~/.ssh/config`, remove `ControlMaster`, `ControlPath`
  and `ControlPersist`, and put `IgnoreUnknown UseKeychain` above any `UseKeychain`.
- **`gh`:** its saved login had expired. Run `gh auth login -h github.com`.
