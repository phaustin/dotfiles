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
(when (eq system-type 'windows-nt)
  (let ((pwsh (executable-find "pwsh")))
    (when pwsh
      (setq explicit-shell-file-name pwsh)
      ;; M-x shell takes its arguments from explicit-<program name>-args
      (set (intern (format "explicit-%s-args" (file-name-nondirectory pwsh)))
           '("-NoLogo"))
      ;; pwsh repeats each command it reads; don't show it twice
      (add-hook 'shell-mode-hook
                (lambda () (setq-local comint-process-echoes t))))))
