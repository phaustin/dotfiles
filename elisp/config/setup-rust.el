;;; setup-rust.el --- rust with eglot/rust-analyzer -*- lexical-binding: t; -*-

;; built-in rust-ts-mode plus eglot (set up in setup-small.el, which also turns
;; on clippy diagnostics).  once per machine:
;;   rustup component add rust-analyzer rust-src
;;   M-x treesit-install-language-grammar RET rust RET
;; C-c f formats with rustfmt, C-c C-c runs a cargo command

(with-eval-after-load 'treesit
  (add-to-list 'treesit-language-source-alist
               '(rust "https://github.com/tree-sitter/tree-sitter-rust" "v0.23.2")))

(add-to-list 'auto-mode-alist '("\\.rs\\'" . rust-ts-mode))
(add-hook 'rust-ts-mode-hook #'eglot-ensure)

(defun rust-cargo (command)
  "Run cargo COMMAND from the nearest directory with a Cargo.toml."
  (interactive (list (read-string "cargo " "run")))
  (let ((default-directory
         (or (locate-dominating-file default-directory "Cargo.toml")
             (user-error "No Cargo.toml above this file"))))
    (compile (concat "cargo " command))))

(defvar rust-ts-mode-map)
(with-eval-after-load 'rust-ts-mode
  (define-key rust-ts-mode-map (kbd "C-c f") #'eglot-format-buffer)
  (define-key rust-ts-mode-map (kbd "C-c C-c") #'rust-cargo))
