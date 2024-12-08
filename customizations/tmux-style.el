;;; -*- lexical-binding: t; -*-


;;; tmux-style.el -*- lexical-binding: t; -*-

(require 'cl-lib)
(require 'tab-bar)
(require 'minibuffer-line)

;; Keep native tabs, but hide the top tab bar.
(customize-set-variable 'tab-bar-show t)
(tab-bar-mode 1)

;; Colors.
(defface sk/tmux-session
  '((t (:foreground "#a8b86c")))
  "Session face.")

(defface sk/tmux-active
  '((t (:foreground "#242830"
         :background "#a8b86c")))
  "Active tab face.")

(defface sk/tmux-inactive
  '((t (:foreground "#d7d7d7"
         :background "#515b43")))
  "Inactive tab face.")

(defun sk/tmux-tabs ()
  "Render native Emacs tabs."
  (mapconcat
   #'identity
   (cl-loop for tab in (tab-bar-tabs)
            for i from 1
            for active = (eq (car tab) 'current-tab)
            for name = (alist-get 'name tab)
            collect
            (propertize
             (format " %d:%s%s "
                     i name (if active "*" ""))
             'face (if active
                       'sk/tmux-active
                     'sk/tmux-inactive)))
   " "))

(defun sk/tmux-status ()
  "Render a global tmux-style status line."
  (concat
   (propertize " personal "
               'face 'sk/tmux-session)
   (sk/tmux-tabs)))

(setq minibuffer-line-format
      '((:eval (sk/tmux-status))))

(minibuffer-line-mode 1)

(set-face-attribute 'minibuffer-line nil
                    :background "#252830"
                    :foreground "#d7d7d7")

(provide 'tmux-style)

