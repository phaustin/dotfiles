;;; setup-spell.el --- flyspell with aspell -*- lexical-binding: t; -*-

;; flyspell runs on ispell.el, so these two ispell variables configure it.
;; The personal dictionary lives in dotfiles so Mac and Linux share it
;; (~/.aspell.en.pws is a symlink to it for command-line aspell).
(require 'flyspell)
;; Windows: aspell comes from MSYS2, whose bin folder is kept off PATH so its
;; compilers and python don't get mixed up with others.
(setq ispell-program-name
      (if (eq system-type 'windows-nt)
          "C:/msys64/ucrt64/bin/aspell.exe"
        "aspell"))
(setq ispell-personal-dictionary "~/repos/dotfiles/aspell.en.pws")

(add-hook 'text-mode-hook #'flyspell-mode)      ; also covers markdown/org
(add-hook 'prog-mode-hook #'flyspell-prog-mode) ; comments and strings only

;;; Commands

(defun flyspell-check-next-highlighted-word ()
  "Jump to the next flyspell error and offer corrections."
  (interactive)
  (flyspell-goto-next-error)
  (flyspell-correct-word-before-point))

(defun my-flyspell--next-error (pos)
  "Return the first flyspell highlight starting at or after POS."
  (let (best)
    (dolist (o (overlays-in pos (point-max)) best)
      (when (and (overlay-get o 'flyspell-overlay)
                 (>= (overlay-start o) pos)
                 (or (null best) (< (overlay-start o) (overlay-start best))))
        (setq best o)))))

(defun my-flyspell-correct-all ()
  "Check the buffer, then offer a correction for each misspelled word in turn.
Dismiss a menu to skip that word; \\[keyboard-quit] stops."
  (interactive)
  (flyspell-buffer)
  (let ((pos (point-min)) ov)
    (while (setq ov (my-flyspell--next-error pos))
      (setq pos (overlay-start ov))
      (goto-char (overlay-end ov))
      (flyspell-correct-word-before-point)
      (setq pos (1+ pos)))
    (message "No more misspelled words")))

;;; Keys

(global-set-key (kbd "<f8>")     'flyspell-correct-word-before-point) ; word at point
(global-set-key (kbd "M-<f8>")   'flyspell-check-next-highlighted-word) ; next error
(global-set-key (kbd "S-<f8>")   'my-flyspell-correct-all)    ; walk through buffer
(global-set-key (kbd "C-M-<f8>") 'flyspell-buffer)            ; highlight only
(global-set-key (kbd "C-S-<f8>") 'flyspell-mode)              ; toggle

;;; Markdown: skip math

;; Skip words inside $...$ and $$...$$.  Uses AUCTeX's texmathp, which reads
;; the text itself, so it works before font-lock has run (e.g. just after
;; typing the closing $).  Also clears any stale highlight on such words.
;; markdown-mode already skips code blocks, so ```{math} fences are covered.
(with-eval-after-load 'markdown-mode
  (require 'texmathp)
  (defun my-markdown-flyspell-skip-math (orig)
    (if (save-excursion (goto-char (1- (point))) (texmathp))
        (let ((b (save-excursion (goto-char (1- (point)))
                                 (bounds-of-thing-at-point 'word))))
          (when b
            (dolist (ov (overlays-in (car b) (cdr b)))
              (when (overlay-get ov 'flyspell-overlay) (delete-overlay ov))))
          nil)
      (funcall orig)))
  (advice-add 'markdown-flyspell-check-word-p :around
              #'my-markdown-flyspell-skip-math))

;;; setup-spell.el ends here
