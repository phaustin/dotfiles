;;; setup-ruff.el --- ruff linting and formatting for python -*- lexical-binding: t; -*-

;; ruff alongside eglot/pyright:
;;   - lint: a flymake backend runs `ruff check` on the buffer as you edit, so
;;     ruff warnings appear next to pyright's (C-c d lists them all)
;;   - format: C-c f sorts imports and formats the buffer with ruff
;; ruff reads the project's pyproject.toml / ruff.toml, because the buffer's
;; file name is passed with --stdin-filename.
;; install ruff once per machine: pixi global install ruff

(require 'flymake)
(require 'json)

(defgroup ruff nil "Ruff linting and formatting." :group 'python)

(defcustom ruff-executable "ruff"
  "Name or path of the ruff executable."
  :type 'string)

(defvar-local ruff--flymake-proc nil
  "The ruff process currently checking this buffer.")

(defun ruff--stdin-filename ()
  "File name that tells ruff which project config to use."
  (or buffer-file-name (expand-file-name "stdin.py")))

(defun ruff--position (loc)
  "Buffer position of ruff LOC, a hash with 1-based row and column."
  (save-excursion
    (goto-char (point-min))
    (forward-line (1- (gethash "row" loc)))
    (min (line-end-position)
         (+ (point) (1- (gethash "column" loc))))))

(defun ruff-flymake (report-fn &rest _args)
  "Flymake backend: run `ruff check' on the buffer, call REPORT-FN with results."
  (unless (executable-find ruff-executable)
    (error "Cannot find ruff (install with: pixi global install ruff)"))
  (when (process-live-p ruff--flymake-proc)
    (kill-process ruff--flymake-proc))
  (let ((source (current-buffer)))
    (save-restriction
      (widen)
      (setq ruff--flymake-proc
            (make-process
             :name "ruff-flymake"
             :noquery t
             :connection-type 'pipe
             :buffer (generate-new-buffer " *ruff-flymake*")
             :stderr (get-buffer-create " *ruff-flymake-stderr*")
             :command (list ruff-executable "check" "--output-format=json"
                            "--no-fix" "--exit-zero" "--quiet"
                            "--stdin-filename" (ruff--stdin-filename) "-")
             :sentinel
             (lambda (proc _event)
               (when (memq (process-status proc) '(exit signal))
                 (unwind-protect
                     ;; ignore output from a run superseded by a newer one
                     (if (with-current-buffer source
                           (eq proc ruff--flymake-proc))
                         (with-current-buffer (process-buffer proc)
                           (goto-char (point-min))
                           (let ((items (condition-case nil
                                            (json-parse-buffer)
                                          (error nil))))
                             (if (not (vectorp items))
                                 (funcall report-fn :panic
                                          :explanation "ruff produced no JSON")
                               (funcall
                                report-fn
                                (with-current-buffer source
                                  (mapcar
                                   (lambda (d)
                                     (let* ((beg (ruff--position (gethash "location" d)))
                                            (end (ruff--position (gethash "end_location" d)))
                                            (code (gethash "code" d))
                                            (code (if (stringp code) code "syntax")))
                                       (flymake-make-diagnostic
                                        source beg (max end (1+ beg))
                                        (if (equal code "syntax") :error :warning)
                                        (format "Ruff [%s]: %s" code
                                                (gethash "message" d)))))
                                   items))))))
                       (flymake-log :warning "Canceling obsolete check %s" proc))
                   (kill-buffer (process-buffer proc)))))))
      (process-send-region ruff--flymake-proc (point-min) (point-max))
      (process-send-eof ruff--flymake-proc))))

(defun ruff--filter-buffer (args file)
  "Pipe the buffer through ruff with ARGS, as if it were FILE.
Return ruff's output, or nil if ruff failed."
  (let ((input (current-buffer)))
    (with-temp-buffer
      (let* ((out (current-buffer))
             (status (with-current-buffer input
                      (save-restriction
                        (widen)
                        (apply #'call-process-region (point-min) (point-max)
                               ruff-executable nil (list out nil) nil
                               (append args (list "--quiet"
                                                  "--stdin-filename" file "-")))))))
        (when (eql status 0) (buffer-string))))))

(defun ruff-format-buffer ()
  "Sort imports and format the current buffer with ruff, keeping point."
  (interactive)
  (unless (executable-find ruff-executable)
    (user-error "Cannot find ruff (install with: pixi global install ruff)"))
  (let* ((file (ruff--stdin-filename))
         (sorted (ruff--filter-buffer
                  '("check" "--select" "I" "--fix-only" "--exit-zero") file))
         (formatted (and sorted
                         (with-temp-buffer
                           (insert sorted)
                           (ruff--filter-buffer '("format") file)))))
    (cond
     ((null formatted)
      (user-error "ruff could not format the buffer (syntax error?)"))
     ((string= formatted (save-restriction (widen) (buffer-string)))
      (message "ruff: already formatted"))
     (t
      (let ((new (current-buffer)))
        (with-temp-buffer
          (insert formatted)
          (let ((src (current-buffer)))
            (with-current-buffer new
              (save-restriction
                (widen)
                ;; minimal edit, so point, marks and undo behave
                (replace-buffer-contents src 1.0 100))))))
      (message "ruff: formatted")))))

(defun ruff-flymake-setup ()
  "Add ruff to flymake in this buffer, next to eglot's pyright diagnostics."
  (when (and (derived-mode-p 'python-base-mode)
             (executable-find ruff-executable))
    ;; ruff replaces python-mode's own pyflakes backend, which fails with
    ;; "Cannot find a suitable checker" wherever pyflakes isn't installed
    (remove-hook 'flymake-diagnostic-functions #'python-flymake t)
    (add-hook 'flymake-diagnostic-functions #'ruff-flymake nil t)
    (flymake-mode 1)))

;; eglot resets flymake's backends when it takes over a buffer, so add ruff
;; after that; python-base-mode-hook covers buffers without eglot.
(add-hook 'eglot-managed-mode-hook #'ruff-flymake-setup)
(add-hook 'python-base-mode-hook #'ruff-flymake-setup)

(with-eval-after-load 'python
  (define-key python-base-mode-map (kbd "C-c f") #'ruff-format-buffer))

;; MyST notebooks: C-c f in a markdown buffer fixes and formats the code
;; cells the same way the e440_clouds pre-commit hook does.  jupytext hands
;; the notebook to ruff as an .ipynb, so ruff's notebook mode applies
;; (cell-aware import sorting, IPython magics, display expressions).
;; Plain markdown files with no code cells come through unchanged.
;; jupytext comes from PATH, or else from the file's pixi project.

(defun myst-ruff--jupytext (args)
  "Run jupytext with ARGS, output to *myst-ruff*.  Return the exit status."
  (let* ((root (locate-dominating-file buffer-file-name "pixi.lock"))
         (default-directory (or root default-directory))
         (cmd (cond ((executable-find "jupytext") '("jupytext"))
                    ((and root (executable-find "pixi")) '("pixi" "run" "jupytext"))
                    (t (user-error
                        "Cannot find jupytext (not on PATH, no pixi project)")))))
    (apply #'call-process (car cmd) nil (get-buffer-create "*myst-ruff*") nil
           (append (cdr cmd) args))))

(defun myst-ruff ()
  "Fix and format the code cells of the current MyST notebook with ruff.
Lint problems ruff cannot fix are listed in *myst-ruff*."
  (interactive)
  (unless buffer-file-name
    (user-error "Buffer is not visiting a file"))
  (unless (executable-find ruff-executable)
    (user-error "Cannot find ruff (install with: pixi global install ruff)"))
  (save-buffer)
  (with-current-buffer (get-buffer-create "*myst-ruff*")
    (let ((inhibit-read-only t)) (erase-buffer)))
  (let* ((ruff (shell-quote-argument ruff-executable))
         (file buffer-file-name)
         (status (myst-ruff--jupytext
                  (list "--quiet" "--pipe-fmt" "ipynb"
                        "--pipe" (concat ruff " check --fix-only --stdin-filename nb.ipynb -")
                        "--pipe" (concat ruff " format --stdin-filename nb.ipynb -")
                        file))))
    (unless (eql status 0)
      (display-buffer "*myst-ruff*")
      (user-error "myst-ruff: jupytext/ruff failed, see *myst-ruff*"))
    (revert-buffer t t t)
    ;; report what is left; --warn-only so jupytext doesn't stop on it
    ;; (no --quiet here: it would hide ruff's report)
    (myst-ruff--jupytext
     (list "--warn-only" "--pipe-fmt" "ipynb"
           "--check" (concat ruff " check --output-format concise"
                             " --stdin-filename nb.ipynb -")
           file))
    (if (with-current-buffer "*myst-ruff*"
          (goto-char (point-min))
          (re-search-forward "^nb\\.ipynb:" nil t))
        (progn (display-buffer "*myst-ruff*")
               (message "myst-ruff: formatted; remaining issues in *myst-ruff*"))
      (message "myst-ruff: formatted, no lint issues"))))

(with-eval-after-load 'markdown-mode
  (define-key markdown-mode-map (kbd "C-c f") #'myst-ruff))

(provide 'setup-ruff)
;;; setup-ruff.el ends here
