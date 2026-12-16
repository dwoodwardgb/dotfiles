;;; init.el --- Personal Emacs configuration -*- lexical-binding: t; -*-
(use-package markdown-mode
  :ensure t
  :custom
  (markdown-hide-markup t))

(custom-set-variables
 ;; custom-set-variables was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 '(package-selected-packages nil))
(custom-set-faces
 ;; custom-set-faces was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 )

;; Enable Vim keybindings
(use-package evil
  :ensure t
  :config
  (evil-mode 1))

;; Disable lockfiles (.#file), auto-save (#file#), and backups (file~)
(setq create-lockfiles nil
      auto-save-default nil
      make-backup-files nil)

;; Vim-like smooth line-by-line scrolling
(setq scroll-conservatively 101
      scroll-margin 2) ;; Equivalent to Vim's `set scrolloff=5`

;; Mouse wheel / trackpad scrolling and click-to-position in terminal Emacs.
(xterm-mouse-mode 1)

;; Tree-sitter syntax highlighting using Emacs's built-in *-ts-modes.
;; One-time setup: M-x my/install-ts-grammars (needs git + a C compiler),
;; then restart Emacs.
(let ((ts "https://github.com/tree-sitter/tree-sitter-")
      (tsg "https://github.com/tree-sitter-grammars/tree-sitter-"))
  (setq treesit-language-source-alist
        `((bash       ,(concat ts "bash"))
          (c          ,(concat ts "c"))
          (c-sharp    ,(concat ts "c-sharp"))
          (cmake      "https://github.com/uyha/tree-sitter-cmake")
          (cpp        ,(concat ts "cpp"))
          (css        ,(concat ts "css"))
          (dockerfile "https://github.com/camdencheek/tree-sitter-dockerfile")
          (elixir     "https://github.com/elixir-lang/tree-sitter-elixir")
          (go         ,(concat ts "go"))
          (gomod      "https://github.com/camdencheek/tree-sitter-go-mod")
          (heex       "https://github.com/phoenixframework/tree-sitter-heex")
          (html       ,(concat ts "html"))
          (java       ,(concat ts "java"))
          (javascript ,(concat ts "javascript"))
          (json       ,(concat ts "json"))
          (lua        ,(concat tsg "lua"))
          (python     ,(concat ts "python"))
          (ruby       ,(concat ts "ruby"))
          (rust       ,(concat ts "rust"))
          (toml       ,(concat tsg "toml"))
          (tsx        ,(concat ts "typescript") nil "tsx/src")
          (typescript ,(concat ts "typescript") nil "typescript/src")
          (yaml       ,(concat tsg "yaml")))))

(defun my/install-ts-grammars ()
  "Download and compile every grammar in `treesit-language-source-alist'.
Grammars that are already installed are skipped."
  (interactive)
  (dolist (entry treesit-language-source-alist)
    (let ((lang (car entry)))
      (unless (treesit-language-available-p lang)
        (message "Installing tree-sitter grammar: %s" lang)
        (treesit-install-language-grammar lang)))))

;; Use these ts-modes automatically instead of the regex-based modes.
;; scss, xml, sql, diff, asm, zsh and markdown keep their classic modes,
;; which already highlight without a grammar.
(setopt treesit-enabled-modes
      '(bash-ts-mode c-ts-mode c++-ts-mode cmake-ts-mode csharp-ts-mode
        css-ts-mode dockerfile-ts-mode elixir-ts-mode heex-ts-mode
        go-ts-mode go-mod-ts-mode java-ts-mode js-ts-mode
        json-ts-mode lua-ts-mode python-ts-mode ruby-ts-mode rust-ts-mode
        toml-ts-mode tsx-ts-mode typescript-ts-mode yaml-ts-mode))

;; Like nvim: install a missing grammar automatically when a file needs it.
(setopt treesit-auto-install-grammar 'always)

;; Like nvim: on startup, install every missing grammar in a background
;; Emacs process so the UI never blocks.  Progress shows up in the
;; *ts-grammars* buffer.  Restart Emacs after it finishes.
(defun my/install-ts-grammars-async ()
  "Install all missing tree-sitter grammars in a background process."
  (let ((missing (seq-remove #'treesit-language-available-p
                             (mapcar #'car treesit-language-source-alist))))
    (when (and missing (not (get-process "ts-grammars")))
      (message "Installing tree-sitter grammars in background: %s" missing)
      (make-process
       :name "ts-grammars"
       :buffer "*ts-grammars*"
       :command
       (list (expand-file-name invocation-name invocation-directory)
             "-Q" "--batch"
             "--eval" (format "(setq user-emacs-directory %S)" user-emacs-directory)
             "--eval" (format "(setq treesit-language-source-alist '%S)"
                              treesit-language-source-alist)
             "--eval" (format "(dolist (l '%S) (treesit-install-language-grammar l))"
                              missing))
       :sentinel (lambda (_proc event)
                   (message "tree-sitter grammar install: %s (restart Emacs to use them)"
                            (string-trim event)))))))

(add-hook 'emacs-startup-hook #'my/install-ts-grammars-async)

;; Sync the kill ring (evil's default register) with the macOS clipboard
;; in terminal Emacs, like nvim's `clipboard=unnamedplus`.  GUI Emacs
;; already does this natively.
(unless (display-graphic-p)
  (defun my/clipboard-copy (text)
    (let ((process-connection-type nil)
          (proc (start-process "pbcopy" nil "pbcopy")))
      (process-send-string proc text)
      (process-send-eof proc)))
  (defun my/clipboard-paste ()
    (let ((text (shell-command-to-string "pbpaste")))
      ;; Return nil when unchanged so Emacs doesn't push a duplicate.
      (unless (or (string-empty-p text) (string= text (car kill-ring)))
        text)))
  (setq interprogram-cut-function #'my/clipboard-copy
        interprogram-paste-function #'my/clipboard-paste))
