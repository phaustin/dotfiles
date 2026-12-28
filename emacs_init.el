;;; -*- lexical-binding: t; -*-
;; require package
(require 'package)

;; add melpa stable
(add-to-list 'package-archives
         '("melpa-stable" . "https://stable.melpa.org/packages/"))

;; add melpa
;; (add-to-list 'package-archives
;;              '("melpa" . "http://melpa.milkbox.net/packages/"))

;;(package-refresh-contents)

;; Initialise packages
;(package-initialize)

;; add use package
;;(package-install 'use-package)
;;
;; needed for dirtrack prompt in .bashrc
;;
(setenv "EMACS" "TRUE")
;;
;; Emacs.app launched from the Dock/Finder doesn't inherit the shell
;; environment, so copy PATH plus every variable exported in
;; dot_zsh_exports from an interactive login zsh.
;;
(when (memq window-system '(mac ns))
  (require 'exec-path-from-shell)
  (setq exec-path-from-shell-arguments '("-l" "-i")    ; -i so ~/.zshrc is read
        exec-path-from-shell-check-startup-files nil)  ; ...and don't warn about it
  (setq exec-path-from-shell-variables
        (append '("PATH" "MANPATH")
                (with-temp-buffer
                  (insert-file-contents "~/repos/dotfiles/dot_zsh_exports")
                  (let (vars)
                    (while (re-search-forward
                            "^export \\([A-Za-z_][A-Za-z0-9_]*\\)=" nil t)
                      (push (match-string 1) vars))
                    (nreverse vars)))))
  (exec-path-from-shell-initialize))
;; https://emacs.stackexchange.com/questions/74289/emacs-28-2-error-in-macos-ventura-image-type-invalid-image-type-svg
(setq image-types (cons 'svg image-types))
;; ;; Bootstrap `use-package'
;; (unless (package-installed-p 'use-package)
;;   (package-refresh-contents)
;;   (package-install 'use-package))
;
; loop over config files and load
                                        ;
(setq relative-config-dir "~/repos/dotfiles/elisp/")
(setq setup-files-dir "config/")
(setq dot-files 
      (mapcar (lambda (item) (concat relative-config-dir setup-files-dir item))
           (list "setup-auctex.el"
                 ;;filladapt, highlight-region, plocal, browse-kiil-ring, highlight-chars
                 ;;browse-url, gist, magit, python
                 "setup-small.el"
                 ;; ruff lint (flymake) and format (C-c f) for python
                 "setup-ruff.el"
                 ;; rust-ts-mode with eglot/rust-analyzer, cargo (C-c C-c)
                 "setup-rust.el"
                 ;; os specific
                 "setup-os.el"
                 ;; flyspell + aspell, keys on F8, skip markdown math
                 "setup-spell.el"
                 )))
(dolist (file dot-files) (load-file file))

;end modernize



(setq grep-command "grep -n -H -i ")


(defun choose-csh1 (&optional re-assign)
  "Set a key to a buffer"
  (interactive "P")
  (switch-to-buffer "s1"))

(defun choose-csh2 (&optional re-assign)
  "Set a key to a buffer"
  (interactive "P")
  (switch-to-buffer "s2"))

(defun choose-python (&optional re-assign)
  "Set a key to a buffer"
  (interactive "P")
  (switch-to-buffer "*ABI Ipython*"))


(defun research (&optional re-assign)
  "Set a key to a buffer"
  (interactive "P")
  (switch-to-buffer "research.org"))


(defun teaching (&optional re-assign)
  "Set a key to a buffer"
  (interactive "P")
  (switch-to-buffer "teaching.org"))

(defun admin (&optional re-assign)
  "Set a key to a buffer"
  (interactive "P")
  (switch-to-buffer "admin.org"))

(defun personal (&optional re-assign)
  "Set a key to a buffer"
  (interactive "P")
  (switch-to-buffer "personal.org"))

(defun home (&optional re-assign)
  "Set a key to a buffer"
  (interactive "P")
  (switch-to-buffer "home.org"))

(defun refile (&optional re-assign)
  "Set a key to a buffer"
  (interactive "P")
  (switch-to-buffer "refile.org"))

(make-shell "s1")    ; Create a shell called "s1"
(other-window 1)
(make-shell "s2")    ; Create another shell in the other window

(put 'downcase-region 'disabled nil)

;; ;######################


(defun home ()
   (interactive)
   (find-file "~/gdrive/org/home.org")
)

(defun diary ()
   (interactive)
   (find-file "~/gdrive/org/diary.org")
)


(defun research ()
   (interactive)
   (find-file "~/gdrive/org/research.org")
)

(defun refile ()
   (interactive)
   (find-file "~/gdrive/org/refile.org")
)


(defun teaching ()
   (interactive)
   (find-file "~/gdrive/org/teaching.org")
)

(defun admin ()
   (interactive)
   (find-file "~/gdrive/org/admin.org")
)


(defun personal ()
   (interactive)
   (find-file "~/gdrive/org/personal.org")
)

(defun tasks ()
  (interactive)
  (find-file "~/gdrive/org/tasks.org")
  )


;;(gtd)
;; research, admin and teaching.org aren't in the Google Drive org folder on Windows
(unless (eq system-type 'windows-nt)
  (research)
  (admin)
  (teaching))
;; (personal)
;; (refile)
;; (tasks)

;(global-set-key "\C-cp" 'diary)
;(global-set-key "\C-cr" 'research)
;(global-set-key "\C-ci" 'teaching)
;(global-set-key "\C-cw" 'admin)
;(global-set-key "\C-cg" 'home)
;(global-set-key "\C-ct" 'refile)

;; (key-chord-define-global "--"
;;                          (lambda ()
;;                            "Insert an underscore"
;;                            (interactive)
;;                            (insert "_")))


;; ;; (put 'dired-find-alternate-file 'disabled nil)


;; ;; (defvar server-buffer-clients)
;; ;; (when (and (fboundp 'server-start) (string-equal (getenv "TERM") 'xterm))
;; ;;   (server-start)
;; ;;   (defun fp-kill-server-with-buffer-routine ()
;; ;;     (and server-buffer-clients (server-done)))
;; ;;   (add-hook 'kill-buffer-hook 'fp-kill-server-with-buffer-routine))

;; ;; (setq dired-use-ls-dired nil)


;; ;; ;; don't split windows
;; ;; ;;http://lists.gnu.org/archive/html/emacs-orgmode/2010-04/msg01057.html
;; ;; ;; 1. window gets split horizontally (one on TOP of the other), AND
;; ;; ;; 2. AFTER splitting, further "C-x 4 b" will NOT lead to any more splitting - reuse gets preferred
;; ;; ;; (setq split-height-threshold 2000) ; nil
;; ;; ;; (setq split-width-threshold 2000) ; 100


;; ;; ;;https://stackoverflow.com/questions/23207958/how-to-prevent-emacs-dired-from-splitting-frame-into-more-than-two-windows
;; ;; (setq split-width-threshold (- (window-width) 10))
;; ;; (setq split-height-threshold nil)

;; ;; (defun count-visible-buffers (&optional frame)
;; ;;   "Count how many buffers are currently being shown. Defaults to selected frame."
;; ;;   (length (mapcar #'window-buffer (window-list frame))))

;; ;; (defun do-not-split-more-than-two-windows (window &optional horizontal)
;; ;;   (if (and horizontal (> (count-visible-buffers) 1))
;; ;;       nil
;; ;;     t))

;; ;; (advice-add 'window-splittable-p :before-while #'do-not-split-more-than-two-windows)


;; ;; ;http://www.emacswiki.org/emacs/FrameSize
;; ;; (add-to-list 'default-frame-alist '(height . 55))
;; ;; (add-to-list 'default-frame-alist '(width . 180))
;; ;; (custom-set-faces
;; ;;  ;; custom-set-faces was added by Custom.
;; ;;  ;; If you edit it by hand, you could mess it up, so be careful.
;; ;;  ;; Your init file should contain only one such instance.
;; ;;  ;; If there is more than one, they won't work right.
;; ;;  )

;(setq inhibit-startup-screen t)
;(setq initial-major-mode 'org-mode)
(require 'magit)

;; ;; ;; (require 'ein-loaddefs)
;; ;; ;; (eval-when-compile (require 'ein-notebooklist))
;; ;; ;; (require 'ein)

;; ;; ;http://tex.stackexchange.com/questions/24510/pdflatex-fails-within-emacs-app-but-works-in-terminal
;; ;; ;http://ergoemacs.org/emacs/emacs_env_var_paths.html


(setq-default indent-tabs-mode nil)

(load-theme 'adwaita t)

;; ;; ;; (use-package zenburn-theme
;; ;; ;;   :ensure t
;; ;; ;;   :config
;; ;; ;;   (load-theme 'zenburn t))

;; ;; ;; (use-package anti-zenburn-theme
;; ;; ;;   :ensure t
;; ;; ;;   :config
;; ;; ;;   (load-theme 'anti-zenburn t))


;; ;; (defun markdown-preview-file ()
;; ;;   "use Marked 2 to preview the current file"
;; ;;   (interactive)
;; ;;   (shell-command 
;; ;;    (format "open -a 'Marked 2.app' %s" 
;; ;;            (shell-quote-argument (buffer-file-name))))
;; ;;   )
;; ;; (global-set-key "\C-cm" 'markdown-preview-file)

;; ;; ;;https://www.emacswiki.org/emacs/FlySpell
;; ;; ;; (dolist (hook '(rst-mode-hook))
;; ;; ;;       (add-hook hook (lambda () (flyspell-mode 1))))
      
;; ;; (autoload 'vkill "vkill" nil t)
;; ;; (autoload 'list-unix-processes "vkill" nil t)


;; ;; (autoload 'markdown-mode "markdown-mode"
;; ;;    "Major mode for editing Markdown files" t)
;; ;; (add-to-list 'auto-mode-alist '("\\.text\\'" . markdown-mode))
;; ;; (add-to-list 'auto-mode-alist '("\\.markdown\\'" . markdown-mode))
;; ;; (add-to-list 'auto-mode-alist '("\\.md\\'" . markdown-mode))

(setq org-ellipsis "⤵")
(show-paren-mode 1)


(require 'server)
(unless (server-running-p)
  (server-start))

(setq auto-mode-alist (cons '("\\.txt\\'" . text-mode) auto-mode-alist))

;;http://emacsredux.com/blog/2016/02/07/auto-indent-your-code-with-aggressive-indent-mode/

;; ;; ;;(global-aggressive-indent-mode 1)
;; ;; ;;(add-to-list 'aggressive-indent-excluded-modes 'html-mode)

;; ;; ;(key-chord-define-global "qw" 'eldoro)
;; ;; (setq fill-column 120)

;; ;; ;(setq split-width-threshold nil)
;; ;; (setq split-width-threshold 1 )

;; ;; (custom-set-variables
;; ;;  ;; custom-set-variables was added by Custom.
;; ;;  ;; If you edit it by hand, you could mess it up, so be careful.
;; ;;  ;; Your init file should contain only one such instance.
;; ;;  ;; If there is more than one, they won't work right.
;; ;;  '(dired-listing-switches "-alh")
;; ;;  '(nil nil t)
;; ;;  '(package-selected-packages
;; ;;    '(corfu tempel zenburn-theme yaml-mode yagist web-mode visual-fill-column use-package toml-mode thingatpt+ simpleclip ripgrep rg pelican-mode pdf-tools ox-gfm orglink orgit org-toodledo org-journal org-gcal offlineimap mu4e-maildirs-extension mic-paren matlab-mode material-theme markdown-mode lorem-ipsum json-navigator json-mode indent-tools helm-descbinds grip-mode frame-cmds flymake-json flymake-jslint filladapt fill-column-indicator exec-path-from-shell elpy dired-single dired-narrow desktop+ cpputils-cmake cmake-mode browse-kill-ring bm auto-package-update auto-complete anti-zenburn-theme))
;; ;;  '(tempel-path "~/gdrive/phil_files/emacs/snippets/*eld")
;; ;;  '(warning-suppress-types
;; ;;    '(((package reinitialization))
;; ;;      ((package reinitialization)))))
;; ;; ;(require 'better-defaults)
;; ;; ;(load-theme 'material t)


;; ;; ;http://mbork.pl/2017-02-26_other-window-or-switch-buffer
;; ;; (defun other-window-or-switch-buffer ()
;; ;;   "Call `other-window' if more than one window is visible, switch
;; ;; to next buffer otherwise."
;; ;;   (interactive)
;; ;;   (if (one-window-p)
;; ;; 	  (switch-to-buffer nil)
;; ;; 	(other-window 1)))

;; spell check keys are in elisp/config/setup-spell.el
(global-set-key (kbd "C-<f8>") 'fill-paragraph)


;https://www.masteringemacs.org/article/evaluating-elisp-emacs

;; ;; (require 'auto-complete)
;; ;; (add-hook 'emacs-lisp-mode-hook 'ielm-auto-complete)

;; ;; (defun ielm-auto-complete ()
;; ;;   "Enables `auto-complete' support in \\[ielm]."
;; ;;   (setq ac-sources '(ac-source-functions
;; ;;                      ac-source-variables
;; ;;                      ac-source-features
;; ;;                      ac-source-symbols
;; ;;                      ac-source-words-in-same-mode-buffers))
;; ;;   (add-to-list 'ac-modes 'inferior-emacs-lisp-mode)
;; ;;   (auto-complete-mode 1))
;; ;; (add-hook 'ielm-mode-hook 'ielm-auto-complete)

;; ;; (defun my-ielm-mode-defaults ()
;; ;;   (turn-on-eldoc-mode))

;; ;; (setq my-ielm-mode-hook 'my-ielm-mode-defaults)

;; ;; ;https://stackoverflow.com/questions/17118305/how-do-i-print-a-string-in-emacs-lisp-with-ielm
;; ;; (add-hook 'ielm-mode-hook (lambda () (run-hooks 'my-ielm-mode-hook)))

;; ;; (defun p (x) (move-end-of-line 0) (insert (format "\n%s" x)))

;; ;; (setq backup-directory-alist '(("." . "~/.emacs.d/backup"))
;; ;;   backup-by-copying t    ; Don't delink hardlinks
;; ;;   version-control t      ; Use version numbers on backups
;; ;;   delete-old-versions t  ; Automatically delete excess backups
;; ;;   kept-new-versions 20   ; how many of the newest versions to keep
;; ;;   kept-old-versions 5    ; and how many of the old
;; ;;   )

;; ;; ;;https://github.com/purcell/flymake-json
;; ;; (add-hook 'json-mode-hook 'flymake-json-load)

;; ;; ;; (setq browse-url-browser-function 'browse-url-generic
;; ;; ;;       browse-url-generic-program "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome")

(setq browse-url-browser-function 'browse-url-generic
      browse-url-generic-program "/usr/bin/google-chrome")

(when (memq window-system '(mac ns))
   (setq browse-url-browser-function 'browse-url-generic
      browse-url-generic-program "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"))

;; Windows: use the default browser
(when (eq system-type 'windows-nt)
  (setq browse-url-browser-function 'browse-url-default-browser))


(global-set-key "\C-xw" 'browse-url)

;; ;; ;https://www.emacswiki.org/emacs/CuaMode
;; ;; ;; (cua-mode t)
;; ;; ;;     (setq cua-auto-tabify-rectangles nil) ;; Don't tabify after rectangle commands
;; ;; ;;     (transient-mark-mode 1) ;; No region when it is not highlighted
;; ;; ;;     (setq cua-keep-region-after-copy t) ;; Standard Windows behaviour





(put 'upcase-region 'disabled nil)


(defun select-keys ()
  "Set up key bindings to allow assignment of buffers to function keys"
  (interactive)
  (global-set-key [f10] 'choose-a-buffer)
  (global-set-key [f11] 'choose-a-buffer)
  (global-set-key [f12] 'choose-a-buffer))

(select-keys) ; choose-a-buffer for keys f3 and f9-f12


(global-set-key [f7] 'org-toggle-link-display)
(global-set-key [f6] 'auto-fill-mode) 
(global-set-key (kbd "<f5>") #'deadgrep)
(global-set-key [f3] 'visual-fill-column-mode) 
(global-set-key [f2] 'choose-csh2) 
(global-set-key [f1] 'choose-csh1) 
(global-set-key "\C-c \C-o" 'org-gtd-organize)


(use-package bm
  :bind (("<C-f9>" . bm-toggle)
         ("<f9>" . bm-next)
         ("<S-f>" . bm-previous)))

;; https://github.com/dajva/rg.el

(require 'rg)
(rg-enable-default-bindings)

;; ;; (setq save-interprogram-paste-before-kill t)
(custom-set-variables
 ;; custom-set-variables was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 '(org-agenda-files nil)
 '(package-selected-packages
   '(auctex auto-package-update bm browse-kill-ring cdlatex corfu deadgrep desktop+
            edit-indirect exec-path-from-shell math-preview filladapt flymake-json json-mode
            json-navigator magit markdown-mode org org-gtd org-journal
            ox-gfm rg tempel use-package visual-fill-column yaml-mode)))
(custom-set-faces
 ;; custom-set-faces was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 )

(setq TeX-view-program-list `(("xpdf" "xpdf -fullscreen %o")))
(setq TeX-view-program-selection `((output-pdf "xpdf")))

(setq homedir (expand-file-name "~"))
(setq rg-executable (if (eq system-type 'windows-nt)
                        (executable-find "rg")
                      (format "%s/.cargo/bin/rg" homedir)))
(rg-enable-default-bindings)

(with-eval-after-load 'markdown-mode
  (define-key markdown-mode-map (kbd "C-c C-l") 'org-insert-link))

;; ---- MyST markdown + math ----
(use-package markdown-mode
  :ensure t
  :mode ("\\.md\\'" . markdown-mode)
  :init (setq-default markdown-enable-math t)
  ;; Bind here, not in math-preview's block: there use-package waits for
  ;; math-preview to load before binding, which never happens.
  :bind (:map markdown-mode-map
         ("C-c m p" . math-preview-at-point)
         ("C-c m a" . math-preview-all)
         ("C-c m c" . math-preview-clear-all)
         ("C-c m e" . edit-indirect-region))
  :config
  ;; C-c ' inside ```{code-cell} / ```{math} fences
  (add-to-list 'markdown-code-lang-modes '("{code-cell}" . python-mode))
  (add-to-list 'markdown-code-lang-modes '("{math}" . latex-mode)))

(use-package cdlatex            ; texmathp comes from AUCTeX
  :ensure t
  :hook (markdown-mode . turn-on-cdlatex)
  :init
  (setq cdlatex-math-symbol-prefix ?\;   ; keep ` free for MyST roles/fences
        cdlatex-sub-super-scripts-outside-math-mode nil)
  :config
  (define-key cdlatex-mode-map (kbd "TAB") nil)) ; keep markdown TAB cycling

(use-package edit-indirect      ; select a $$ block, C-c m e -> latex-mode buffer
  :ensure t
  :init (setq edit-indirect-guess-mode-function
              (lambda (&rest _) (latex-mode))))

(use-package math-preview       ; needs: npm install -g git+https://gitlab.com/matsievskiysv/math-preview
  :ensure t
  :commands (math-preview-at-point math-preview-all math-preview-clear-all))

;;https://youtu.be/pSvsAutseO0?si=MJarLYFphpCbr2QH
(setq ediff-window-setup-function 'ediff-setup-windows-plain)
(setq ediff-split-window-function 'split-window-horizontally)

(use-package org-gtd
  :ensure t
  :after org
  :demand t
  :init
  ;; Suppress upgrade warnings (must be set before package loads)
  (setq org-gtd-update-ack "4.0.0")
  ;; Where org-gtd will keep its files (defaults to ~/gtd/)
  (setq org-gtd-directory "~/gdrive/org")

  :custom
  ;; Configure TODO keyword states (options like "TODO(t)" or "DONE(d!)" are fine)
  (org-todo-keywords '((sequence "TODO" "NEXT" "WAIT" "|" "DONE" "CNCL")))

  ;; Map GTD semantic states to your keywords
  (org-gtd-keyword-mapping '((todo . "TODO")
                             (next . "NEXT")
                             (wait . "WAIT")
                             (canceled . "CNCL")))

  :config
  ;; REQUIRED: Enable org-edna for project dependencies
  (org-edna-mode 1)
  (org-gtd-mode 1)
  ;; Add org-gtd files to your agenda (must be in :config so org-gtd-directory is defined).
  ;; A directory entry is valid: org-mode scans every .org file inside it.
  ;; Already using org-agenda-files? Don't overwrite it - merge instead, e.g.:
  ;;   (add-to-list 'org-agenda-files org-gtd-directory)
  (setq org-agenda-files (list org-gtd-directory))

  (global-set-key "\C-cl" 'org-store-link)
  (global-set-key "\C-c \C-l" 'org-insert-link)

  (setq org-return-follows-link t)

  
  :bind
  ;; Global keybindings (work anywhere in Emacs)
  (("C-c d c" . org-gtd-capture)
   ("C-c d e" . org-gtd-engage)
   ("C-c d p" . org-gtd-process-inbox)
   ("C-c d n" . org-gtd-show-all-next)
   ("C-c d s" . org-gtd-reflect-stuck-projects)
   ("C-c d" . org-gtd-command-center)
   

   ;; Keybinding for organizing items (only works in clarify buffers)
   :map org-gtd-clarify-mode-map
   ("C-c c" . org-gtd-organize)

   ;; Quick actions on tasks in agenda views (optional but recommended)
   :map org-agenda-mode-map
   ("C-c ." . org-gtd-agenda-transient)))

;;https://stackoverflow.com/questions/6997387/how-to-archive-all-the-done-tasks-using-a-single-command/27043756#27043756
(defun org-archive-done-tasks ()
  (interactive)
  (org-map-entries
   (lambda ()
     (org-archive-subtree)
     (setq org-map-continue-from (org-element-property :begin (org-element-at-point))))

   "/DONE" 'tree))


(with-eval-after-load 'org-gtd
            (defun my-org-gtd-active-projects ()
              "Show all active projects."
              (interactive)
              (org-gtd-view-show
               '((name . "My Active Projects")
                 (type . active-project)))))

;; (global-set-key (kbd "M-d p") 'my-org-gtd-active-projects)
;; (global-set-key (kbd "M-d o") 'org-gtd-organize)
(keymap-global-set "C-c t a" 'my-org-gtd-active-projects)
(keymap-global-set "C-c t o" 'org-gtd-organize)
(setq modus-themes-common-palette-overrides '((cursor red)))
(load-theme 'modus-vivendi t)
