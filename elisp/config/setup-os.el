;;; -*- lexical-binding: t; -*-
;; (use-package osx-browse
;;   :ensure t
;;   :config
;;   (osx-browse-mode 1)
;;   (global-set-key "\C-xw" 'browse))

;; (setq exec-path
;;       '(
;;         "/usr/local/texlive/2015/bin/x86_64-darwin"
;;         "/Users/phil/bin"
;;         "/usr/local/bin"
;;         "/usr/bin"
;;         "/bin"
;;         "/usr/sbin"
;;         "/Users/phil/.local/bin"
;;         ))

;; (getenv "PATH")
;; (setenv "PATH"
;;         (concat
;;          "/usr/local/texlive/2015/bin/x86_64-darwin" ":"
;;          "/usr/local/bin" ":"
;;          (getenv "PATH")))


;; http://emacs.stackexchange.com/questions/10900/copy-text-from-emacs-to-os-x-clipboard
;; (defun copy-from-osx ()
;;   (shell-command-to-string "/usr/bin/pbpaste"))

;; (defun paste-to-osx (text &optional push)
;;   (let ((process-connection-type nil))
;;     (let ((proc (start-process "/usr/bin/pbcopy" "*Messages*" "pbcopy")))
;;       (process-send-string proc text)
;;       (process-send-eof proc))))

;; (setq interprogram-cut-function 'paste-to-osx)
;; (setq interprogram-paste-function 'copy-from-osx)
;; 


;; Windows: use PowerShell 7 for M-x shell and make-shell (the default is cmd.exe).
;; shell-file-name is left alone, so M-!, grep and compile still use cmdproxy.
;; pwsh picks its input encoding when it starts, so cmdproxy switches the console to
;; UTF-8 (65001) first.  Setting it in the PowerShell profile is too late.
(when (and (eq system-type 'windows-nt) (executable-find "pwsh"))
  (setq explicit-shell-file-name (expand-file-name "cmdproxy.exe" exec-directory)
        ;; M-x shell takes its arguments from explicit-<program name>-args
        explicit-cmdproxy.exe-args '("-c" "chcp 65001 >nul & pwsh -NoLogo"))
  (add-hook 'shell-mode-hook
            (lambda ()
              (let ((proc (get-buffer-process (current-buffer))))
                (when proc
                  (set-process-coding-system proc 'utf-8-dos 'utf-8-unix)))
              ;; pwsh repeats each command it reads; don't show it twice
              (setq-local comint-process-echoes t)
              ;; Emacs saves cmdproxy history to ~/.history; pwsh doesn't need it
              (setq-local comint-input-ring-file-name nil))))
