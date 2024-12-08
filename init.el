;;; -*- lexical-binding: t; -*-
;; Define package repositories
(require 'package)
(setq package-user-dir (expand-file-name "~/.local/share/emacs/elpa/"))

;; Keep Emacs-generated Custom state outside the Git-controlled config.
(setq custom-file
      (expand-file-name "~/.local/state/emacs/custom.el"))

(make-directory (file-name-directory custom-file) t)

(when (file-exists-p custom-file)
  (load custom-file))

(add-to-list 'package-archives
             '("melpa" . "https://melpa.org/packages/") t)
(add-to-list 'package-archives
             '("melpa-stable" . "https://stable.melpa.org/packages/") t)

(add-to-list 'package-pinned-packages '(magit . "melpa-stable") t)

;; Load and activate emacs packages. Do this first so that the
;; packages are loaded before you start trying to modify them.
;; This also sets the load path.
(package-initialize)

;; Download the ELPA archive description if needed.
;; This informs Emacs about the latest versions of all packages, and
;; makes them available for download.
(when (not package-archive-contents)
  (package-refresh-contents))

;; The packages you want installed. You can also install these
;; manually with M-x package-install
;; Add in your own as you wish:
(defvar my-packages
  '(
    paredit
    ace-window
    coffee-mode
    crystal-mode
    yasnippet
    parinfer-rust-mode
    rust-mode
    aggressive-indent
    elixir-mode
    erlang
    evil
    magit
    tagedit
    rainbow-delimiters
    projectile
    smex
    ido-completing-read+
    exec-path-from-shell
    evil-escape
    markdown-mode
    minibuffer-line
    racket-mode
    vs-light-theme
    ))

;; On OS X, an Emacs instance started from the graphical user
;; interface will have a different environment than a shell in a
;; terminal window, because OS X does not run a shell during the
;; login. Obviously this will lead to unexpected results when
;; calling external utilities like make from Emacs.
;; This library works around this problem by copying important
;; environment variables from the user's shell.
;; https://github.com/purcell/exec-path-from-shell
(if (eq system-type 'darwin)
    (add-to-list 'my-packages 'exec-path-from-shell))

(dolist (p my-packages)
  (when (not (package-installed-p p))
    (package-install p)))


;; Place downloaded elisp files in ~/.emacs.d/vendor. You'll then be able
;; to load them.
;;
;; For example, if you download yaml-mode.el to ~/.emacs.d/vendor,
;; then you can add the following code to this file:
;;
;; (require 'yaml-mode)
;; (add-to-list 'auto-mode-alist '("\\.yml$" . yaml-mode))
;; 
;; Adding this code will make Emacs enter yaml mode whenever you open
;; a .yml file
(add-to-list 'load-path "~/.emacs.d/vendor")


;;;;
;; Customization
;;;;


;; Add a directory to our load path so that when you `load` things
;; below, Emacs knows where to look for the corresponding file.
(add-to-list 'load-path "~/.emacs.d/customizations")

;; Sets up exec-path-from-shell so that Emacs will use the correct
;; environment variables
(load "shell-integration.el")

;; These customizations make it easier for you to navigate files,
;; switch buffers, and choose options from the minibuffer.
(load "navigation.el")

;; These customizations change the way emacs looks and disable/enable
;; some user interface elements
(load "ui.el")

;; These customizations make editing a bit nicer.
(load "editing.el")

;; Hard-to-categorize customizations
(load "misc.el")

;; For editing lisps
(load "elisp-editing.el")

;; Langauage-specific
(load "setup-js.el")
(load "setup-c.el")
(load "markdown.el")

(defun santosh/prog-mode-underscores-as-word ()
  "Treat underscores as part of words in programming modes."
  (modify-syntax-entry ?_ "w"))

(add-hook 'prog-mode-hook #'santosh/prog-mode-underscores-as-word)

(setq evil-want-C-u-scroll t)
;; Vim-like scrolling: don't move the window until the cursor reaches an edge.
(setq scroll-margin 0
      scroll-conservatively 101
      scroll-preserve-screen-position t)

(require 'evil)
(evil-mode 1)
(load "evil_custom.el")

(with-eval-after-load 'evil
  (setq evil-symbol-word-search t)
  (define-key evil-normal-state-map (kbd "C-o") #'xref-pop-marker-stack)
  (define-key evil-normal-state-map (kbd "C-i") #'evil-jump-forward)
  (evil-ex-define-cmd "bd" #'sk/kill-buffer-and-close-tab)
  (evil-ex-define-cmd "bdelete" #'sk/kill-buffer-and-close-tab)
)

(unless (getenv "TMUX")
  (load "tmux-style.el"))

(require 'rust-mode)
(require 'yasnippet)
(aggressive-indent-global-mode 0)

