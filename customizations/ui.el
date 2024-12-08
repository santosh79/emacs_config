;;; -*- lexical-binding: t; -*-
;; These customizations change the way emacs looks and disable/enable
;; some user interface elements. Some useful customizations are
;; commented out, and begin with the line "CUSTOMIZE". These are more
;; a matter of preference and may require some fiddling to match your
;; preferences

;; Turn off the menu bar at the top of each frame because it's distracting
(menu-bar-mode -1)

;; Show line numbers
(global-display-line-numbers-mode 1)

;; You can uncomment this to remove the graphical toolbar at the top. After
;; awhile, you won't need the toolbar.
;; (when (fboundp 'tool-bar-mode)
;;   (tool-bar-mode -1))

;; Don't show native OS scroll bars for buffers because they're redundant
(when (fboundp 'scroll-bar-mode)
  (scroll-bar-mode -1))

;; Color Themes
;; Read http://batsov.com/articles/2012/02/19/color-theming-in-emacs-reloaded/
;; for a great explanation of emacs color themes.
;; https://www.gnu.org/software/emacs/manual/html_node/emacs/Custom-Themes.html
;; for a more technical explanation.
(add-to-list 'custom-theme-load-path "~/.emacs.d/themes")
(add-to-list 'load-path "~/.emacs.d/themes")
(mapc #'disable-theme custom-enabled-themes)

;; increase font size for better readability
(set-face-attribute 'default nil :height 350)

;; Uncomment the lines below by removing semicolons and play with the
;; values in order to set the width (in characters wide) and height
;; (in lines high) Emacs will have whenever you start it
(setq initial-frame-alist '((top . 0) (left . 0) (width . 150) (height . 53)))

;; These settings relate to how emacs interacts with your operating system
(setq ;; makes killing/yanking interact with the clipboard
 ;; x-select-enable-clipboard t
 select-enable-clipboard t

 ;; I'm actually not sure what this does but it's recommended?
 ;; x-select-enable-primary t
 select-enable-primary t

 ;; Save clipboard strings into kill ring before replacing them.
 ;; When one selects something in another program to paste it into Emacs,
 ;; but kills something in Emacs before actually pasting it,
 ;; this selection is gone unless this variable is non-nil
 save-interprogram-paste-before-kill t

 ;; Shows all options when running apropos. For more info,
 ;; https://www.gnu.org/software/emacs/manual/html_node/emacs/Apropos.html
 apropos-do-all t

 ;; Mouse yank commands yank at point instead of at click.
 mouse-yank-at-point t)

;; No cursor blinking, it's distracting
(blink-cursor-mode 0)

;; full path in title bar
(setq-default frame-title-format "%b (%f)")

;; don't pop up font menu
(global-set-key (kbd "s-t") '(lambda () (interactive)))

;; no bell
(setq ring-bell-function 'ignore)


(setq display-time-format "%a %b %d %H:%M:%S"
      display-time-interval 1)

(winner-mode 1)

;; smoother, vim-like scrolling
(setq scroll-margin 5
      scroll-conservatively 101
      scroll-step 1)

;; prevent aggressive recentering
(setq auto-window-vscroll nil)

;; preserve screen position when paging
(setq scroll-preserve-screen-position t)

;; optional: better keyboard paging behavior
(setq next-screen-context-lines 5)

;; less jumpy redisplay
(setq fast-but-imprecise-scrolling nil)

(when (display-graphic-p)
  (load-theme 'vs-light t))

;; copy paste
(unless (display-graphic-p)
  (defvar sk/last-clipboard-text nil)

  (defun sk/copy-to-macos-clipboard (text &optional _push)
    (setq sk/last-clipboard-text text)
    (let ((process-connection-type nil))
      (let ((proc (start-process "pbcopy" nil "pbcopy")))
        (process-send-string proc text)
        (process-send-eof proc))))

  (defun sk/paste-from-macos-clipboard ()
    (let ((clip (shell-command-to-string "pbpaste")))
      (unless (string= clip sk/last-clipboard-text)
        (setq sk/last-clipboard-text clip)
        clip)))

  (setq interprogram-cut-function #'sk/copy-to-macos-clipboard
        interprogram-paste-function #'sk/paste-from-macos-clipboard))


;; Clear Emacs background in terminal so it inherits your terminal's slate bg
(defun sk/apply-vim-look (&optional _frame)
  (unless (display-graphic-p)
    (setq frame-background-mode 'dark)
    (set-face-attribute 'default nil
                        :foreground "#e6e6e6"
                        :background "unspecified-bg")
    (set-face-attribute 'line-number nil
                        :foreground "#af875f"
                        :background "unspecified-bg")
    (set-face-attribute 'line-number-current-line nil
                        :foreground "#d7af5f"
                        :background "unspecified-bg"
                        :weight 'bold)
    (set-face-attribute 'cursor nil :background "#ffffff")
    (set-face-attribute 'font-lock-comment-face nil
                        :foreground "#81a2be"
                        :slant 'normal)
    (set-face-attribute 'font-lock-comment-delimiter-face nil
                        :foreground "#81a2be"
                        :slant 'normal)
    (set-face-attribute 'region nil
                    :background 'unspecified
                    :foreground 'unspecified
                    :inverse-video t
                    :extend nil)
    (set-face-attribute 'font-lock-keyword-face nil :foreground "#c594c5")
    (set-face-attribute 'font-lock-type-face nil :foreground "#d7af5f")
    (set-face-attribute 'font-lock-function-name-face nil :foreground "#8abeb7")
    (set-face-attribute 'font-lock-constant-face nil :foreground "#cc6666")
    (set-face-attribute 'font-lock-string-face nil :foreground "#cc6666")
    (set-face-attribute 'font-lock-variable-name-face nil :foreground "#e6e6e6")))

(with-eval-after-load 'elixir-mode
  (set-face-attribute 'elixir-atom-face nil :foreground "#cc6666"))

(add-hook 'emacs-startup-hook #'sk/apply-vim-look)
(add-hook 'after-make-frame-functions #'sk/apply-vim-look)

;; Remove x and + buttons from Emacs tab-bar
(setq tab-bar-close-button-show nil
      tab-bar-new-button-show nil
      tab-bar-separator "")

;; Match Vim's default numberwidth=4 (3 digit columns + 1 space)
;; (setq-default display-line-numbers-width 3)
(setq-default display-line-numbers-width nil)

(setq tab-bar-auto-width nil)

(setq tab-bar-tab-name-format-function
      (lambda (tab i)
        (propertize (concat " " (alist-get 'name tab) " ")
                    'face (funcall tab-bar-tab-face-function tab))))

;; Hide the top tab bar when only 1 tab is open (like Vim's showtabline=1)
(setq tab-bar-show 1)

;; Match Vim's amber Markdown list markers (1., 2.)
(with-eval-after-load 'markdown-mode
  (set-face-attribute 'markdown-list-face nil :foreground "#af875f"))


;; Match Vim's tabline colors: active = white on dark, inactive = black on light grey
(set-face-attribute 'tab-bar nil
                    :background "#e5e5e5"
                    :foreground "#1e222a"
                    :box nil)
(set-face-attribute 'tab-bar-tab nil
                    :background "unspecified-bg"
                    :foreground "#ffffff"
                    :weight 'bold
                    :box nil)
(set-face-attribute 'tab-bar-tab-inactive nil
                    :background "#b2b2b2"
                    :foreground "#1e222a"
                    :box nil)

(defun sk/vim-mode-line-render ()
  (let* ((w     (window-total-width))
         (path  (if buffer-file-name
                    (abbreviate-file-name buffer-file-name)
                  (buffer-name)))
         (mode  (downcase (replace-regexp-in-string "-mode\\'" "" (symbol-name major-mode))))
         (mod   (if (buffer-modified-p) " [+]" ""))
         (ro    (if buffer-read-only " [RO]" ""))
         (meta  (format " [%s]%s%s" mode mod ro))
         (ch    (or (char-after) 0))
         (loc   (count-lines (point-min) (point-max)))
         (pos   (format-mode-line "%p"))
         (right (format "(%d loc) [#%03d 0x%02X]  %d,%d  %s "
                        loc ch ch (line-number-at-pos) (1+ (current-column)) pos))
         (max-path (max 8 (- w (length meta) (length right) 2)))
         (short-path (if (> (length path) max-path)
                         (concat "<" (substring path (- (length path) (1- max-path))))
                       path))
         (left (concat short-path meta))
         (pad  (max 1 (- w (length left) (length right)))))
    (concat left (make-string pad ?\s) right)))

(set-face-attribute 'mode-line nil
                    :background "#ffffff"
                    :foreground "#1e222a"
                    :weight 'bold
                    :box nil)
(set-face-attribute 'mode-line-inactive nil
                    :background "#b2b2b2"
                    :foreground "#1e222a"
                    :box nil)

(setq-default mode-line-format '((:eval (sk/vim-mode-line-render))))
