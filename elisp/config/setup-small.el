;;; -*- lexical-binding: t; -*-
;; (use-package quelpa
;;   :ensure t)

;; (if (require 'quelpa nil t)
;;     (quelpa '(quelpa :repo "quelpa/quelpa" :fetcher github) :upgrade t)
;;   (with-temp-buffer
;;     (url-insert-file-contents "https://raw.github.com/quelpa/quelpa/master/bootstrap.el")
;;     (eval-buffer)))

;(quelpa '(key-chord :fetcher wiki))
;(key-chord-mode 1)
;ey-chord-two-keys-delay 0.03)

;; gfm-mode (GitHub-flavored, derived from markdown-mode) for .md files:
;; underscores inside words like find_esat are not read as italics
(use-package markdown-mode
  :ensure t
  :mode ("\\.md\\'" . gfm-mode))

(use-package filladapt
  :ensure t
  :config (setq-default filladapt-mode t))

;; (use-package rg
;;   (rg-enable-default-bindings)
;;   :ensure t)

;; built-in replacement for dired-single: reuse one dired buffer when moving
;; between directories
(setq dired-kill-when-opening-new-dired-buffer t)

(use-package highlight-region
  :load-path "~/repos/dotfiles/elisp")

(use-package plocal
  :load-path "~/repos/dotfiles/elisp")

(use-package rst
  :load-path "~/repos/dotfiles/elisp")


(use-package visual-fill-column
  :ensure t
  :config
  ;;https://www.emacswiki.org/emacs/VisualLineMode
  (setq-default fill-column 100)
  (setq visual-line-fringe-indicators '(left-curly-arrow right-curly-arrow))
  (add-hook 'minibuffer-setup-hook (lambda () (visual-line-mode -1)))
  (add-hook 'text-mode-hook 'turn-on-visual-line-mode)
  (add-hook 'text-mode-hook 'visual-fill-column-mode))

(use-package desktop+
  :ensure t)

(use-package json-mode
  :ensure t)

(use-package json-navigator
  :ensure t)

;; json-reformat replaced by built-in json-pretty-print / json-pretty-print-buffer

(use-package yaml-mode
  :ensure t)


(use-package browse-kill-ring
  :ensure t
  :config (global-set-key (kbd "C-x C-y") `browse-kill-ring))


(use-package highlight-chars
  :load-path "~/repos/dotfiles/elisp"
  :config
  (add-hook 'font-lock-mode-hook 'hc-highlight-tabs)
  (hc-toggle-highlight-trailing-whitespace)) 


;; (use-package gist
;;   :ensure t)

;; (use-package yagist
;;      :ensure t)


(use-package magit
  :ensure t
  :config
  (global-set-key (kbd "C-x g") 'magit-status))


;; use tree-sitter python-ts-mode when the python grammar is installed, else
;; plain python-mode.  install the grammar once per machine with
;;   M-x treesit-install-language-grammar RET python RET
;; hooks for both modes should go on python-base-mode-hook.
(when (and (fboundp 'treesit-available-p)
           (treesit-available-p)
           (treesit-language-available-p 'python))
  (add-to-list 'major-mode-remap-alist '(python-mode . python-ts-mode)))

;; built-in python-mode: ipython shell and pyflakes from the active conda env
(use-package python
  :ensure nil
  :defer t
  :config
  (setq conda_prefix (getenv "CONDA_PREFIX"))
  (if conda_prefix nil
      (setq conda_prefix (getenv "CONDA_DEFAULT")))
  (setq ipython_path (format "%s/bin/ipython" conda_prefix))
  (setq pyflakes_path (format "%s/bin/pyflakes" conda_prefix))
  (setq python-shell-interpreter ipython_path
        python-shell-interpreter-args "--simple-prompt --matplotlib")
  (setq python-check-command (expand-file-name pyflakes_path)))

;; eglot (built in) with pyright for python: completion (shown by corfu),
;; go-to-definition (M-.), docs (eldoc), and type-check diagnostics via flymake.
;; needs pyright-langserver on PATH: npm install -g pyright
;; json and yaml buffers also get eglot, for syntax (and yaml schema) errors
;; via flymake; eglot already knows these servers, which need to be on PATH:
;;   /opt/homebrew/bin/npm install -g vscode-langservers-extracted yaml-language-server
;; (use homebrew's npm: with a pixi env active, npm -g installs into that env)
;; keep pixi environments out of projects that aren't git repos (project.el
;; only uses .gitignore under git): otherwise pyright's "watch **" request
;; makes eglot watch every folder in .pixi (thousands), and the server dies
(dolist (dir '(".pixi" ".ipynb_checkpoints"))
  (add-to-list 'vc-directory-exclusion-list dir))

(use-package eglot
  :ensure nil
  :defer t
  :hook (((python-mode python-ts-mode) . eglot-ensure)
         ((json-mode json-ts-mode yaml-mode yaml-ts-mode) . eglot-ensure))
  :bind (:map eglot-mode-map
              ("C-c r" . eglot-rename)
              ("C-c a" . eglot-code-actions)
              ("C-c d" . flymake-show-buffer-diagnostics)
              ("M-n" . flymake-goto-next-error)
              ("M-p" . flymake-goto-prev-error))
  :config
  (add-to-list 'eglot-server-programs
               '((python-mode python-ts-mode) . ("pyright-langserver" "--stdio")))
  ;; the json server reports nothing until the client turns validation on
  ;; rust-analyzer: show clippy lints instead of plain cargo check
  (setq-default eglot-workspace-configuration
                '(:json (:validate (:enable t))
                  :rust-analyzer (:check (:command "clippy"))))
  ;; shut down the server when the last python buffer of a project is closed
  (setq eglot-autoshutdown t)
  ;; don't log every JSON-RPC message (big speedup)
  (setq eglot-events-buffer-config '(:size 0 :format full)))

;; Configure Tempel
;; https://github.com/minad/corfu
;; https://github.com/minad/tempel
(use-package tempel
  :ensure t
  ;; Require trigger prefix before template name when completing.
  ;; :custom
  ;; (tempel-trigger-prefix "<")

  :bind (("M-+" . tempel-complete) ;; Alternative tempel-expand
         ("M-*" . tempel-insert))

  :init
  
  (defun tempel-setup-capf ()
    ;; Add the Tempel Capf to `completion-at-point-functions'.
    ;; `tempel-expand' only triggers on exact matches. Alternatively use
    ;; `tempel-complete' if you want to see all matches, but then you
    ;; should also configure `tempel-trigger-prefix', such that Tempel
    ;; does not trigger too often when you don't expect it. NOTE: We add
    ;; `tempel-expand' *before* the main programming mode Capf, such
    ;; that it will be tried first.
    (setq-local completion-at-point-functions
                (cons #'tempel-expand
                      completion-at-point-functions)))

  (add-hook 'prog-mode-hook 'tempel-setup-capf)
  (add-hook 'text-mode-hook 'tempel-setup-capf)

  ;; Optionally make the Tempel templates available to Abbrev,
  ;; either locally or globally. `expand-abbrev' is bound to C-x '.
 (add-hook 'prog-mode-hook #'tempel-abbrev-mode)
 (global-tempel-abbrev-mode)
)


;; Optional: Add tempel-collection.
;; The package is young and doesn't have comprehensive coverage.
;;(use-package tempel-collection)


(setq tempel-path "~/Dropbox/phil_files/emacs/snippets/*eld")

;; Optional: Use the Corfu completion UI


(use-package corfu
  :ensure t
  :init
  (global-corfu-mode))


;; (use-package yasnippet
;;   :ensure t
;;   :config
;;   (setq yas-triggers-in-field t)
;;   (setq yas-snippet-dirs
;;         '("~/Dropbox/phil_files/emacs/snippets"
;;           yas-installed-snippets-dir))
;;   (yas-global-mode 1) ;; or M-x yas-reload-all if you've started YASnippet already.
;;                                         ;http://orgmode.org/manual/Conflicts.html
;;   (yas-reload-all)
;;   (add-hook 'prog-mode-hook #'yas-minor-mode)
;;   (add-hook 'org-mode-hook
;;             (lambda ()
;;               (setq-local yas/trigger-key [tab])
;;               (define-key yas/keymap [tab] 'yas/next-field-or-maybe-expand))))

(use-package org-crypt
  :config
  (org-crypt-use-before-save-magic)
  ;; GPG key to use for encryption
  ;; Either the Key ID or set to nil to use symmetric encryption.
  (setq org-crypt-key nil))


(use-package auto-package-update
  :ensure t)

;; https://github.com/rranelli/auto-package-update.el
;; (auto-package-update-maybe)
;; (auto-package-update-now)


;; ripgrep.el is archived; M-x rip now runs rg.el's search (rg is set up in emacs_init.el)
(defalias 'rip 'rg)



;; exec-path-from-shell is configured in emacs_init.el


;; ;;https://github.com/purcell/exec-path-from-shell
;; (use-package exec-path-from-shell
;;   :ensure t
;;   :config
;;   (when (memq window-system '(mac ns))
;;     (setq exec-path-from-shell-variables (quote ("PATH" "MANPATH" "e340" "e340o" "e340n" "ecopy" "oecopy"
;;                                                  "or" "rm" "e340lib" "a500n" "a500d" "d340" "g340"
;;                                                  "e213" "e213s" "a405" "e582" "sphinxlib" "g211" "g340" "g211old")))))





