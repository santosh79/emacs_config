;;; -*- lexical-binding: t; -*-

(defconst my-desktop-dir
  (expand-file-name "~/.local/state/emacs/desktop/"))

(make-directory my-desktop-dir t)

(setq desktop-path (list my-desktop-dir)
      desktop-dirname my-desktop-dir)

(require 'cl-lib)

(defvar sk/buffer-before-scratch nil
  "Buffer to return to when toggling out of *scratch*.")

(defun sk/toggle-scratch ()
  "Toggle between *scratch* and the previous buffer."
  (interactive)
  (if (string= (buffer-name) "*scratch*")
      (switch-to-buffer (if (buffer-live-p sk/buffer-before-scratch)
                            sk/buffer-before-scratch
                          (other-buffer (current-buffer) t)))
    (setq sk/buffer-before-scratch (current-buffer))
    (switch-to-buffer "*scratch*")))

(defun sk/open-evil-custom ()
  "Open evil_custom.el in a new tab."
  (interactive)
  (find-file-other-tab (expand-file-name "~/.emacs.d/customizations/evil_custom.el")))

(defun sk/ibuffer-other-tab ()
  "Open Ibuffer in a new tab, or switch to its tab if already open."
  (interactive)
  (let* ((buf (get-buffer "*Ibuffer*"))
         (other-tab (and buf
                         (bound-and-true-p tab-bar-mode)
                         (tab-bar-get-buffer-tab buf t))))
    (cond
     ;; Already visible in the current tab: focus and refresh.
     ((and buf (get-buffer-window buf))
      (select-window (get-buffer-window buf))
      (ibuffer-update nil t))

     ;; Already open in another tab: switch to that tab and refresh.
     (other-tab
      (if-let ((idx (alist-get 'index other-tab)))
          (tab-bar-select-tab (1+ idx))
        (tab-bar-switch-to-tab (alist-get 'name other-tab)))
      (when-let ((win (get-buffer-window buf)))
        (select-window win))
      (ibuffer-update nil t))

     ;; Otherwise: open Ibuffer in a new tab.
     (t
      (tab-new)
      (ibuffer)))))

(defun sk/projectile-find-file-or-tab ()
  "Find a file in the current Projectile project.
If the file is already displayed in another tab, switch to that tab.
If it is displayed in the current tab, focus its window.
Otherwise, open it in a new tab."
  (interactive)
  (let* ((project-root (projectile-acquire-root))
         (file (projectile-completing-read
                "Find file: "
                (projectile-project-files project-root)))
         (full-path (expand-file-name file project-root))
         (buf (find-buffer-visiting full-path))
         (other-tab (and buf
                         (bound-and-true-p tab-bar-mode)
                         (tab-bar-get-buffer-tab buf t))))
    (cond
     ;; Already visible in the current tab: just focus it.
     ((and buf (get-buffer-window buf))
      (select-window (get-buffer-window buf)))

     ;; Already open in another tab: switch to that tab.
     (other-tab
      (if-let ((idx (alist-get 'index other-tab)))
          (tab-bar-select-tab (1+ idx))
        (tab-bar-switch-to-tab (alist-get 'name other-tab)))
      (when-let ((win (get-buffer-window buf)))
        (select-window win)))

     ;; Not open in any tab: open it in a new tab.
     (t
      (find-file-other-tab full-path)
      (run-hooks 'projectile-find-file-hook)))))

(defun sk/switch-to-buffer-prioritize-tabs ()
  "Switch buffers, prioritizing buffers open in other tabs.
If the selected buffer is already displayed in another tab, switch to that tab."
  (interactive)
  (let* ((all-bufs
          (cl-remove-if (lambda (name) (string-prefix-p " " name))
                        (mapcar #'buffer-name (buffer-list))))
         (other-tab-bufs
          (when (bound-and-true-p tab-bar-mode)
            (cl-remove-if-not
             (lambda (name)
               (tab-bar-get-buffer-tab (get-buffer name) t))
             all-bufs)))
         (rest-bufs
          (cl-remove-if (lambda (name) (member name other-tab-bufs))
                        all-bufs))
         (candidates (append other-tab-bufs rest-bufs))
         (choice (ido-completing-read "Switch to buffer: "
                                      candidates nil nil nil
                                      'buffer-name-history))
         (buf (get-buffer choice))
         (tab (and buf
                   (bound-and-true-p tab-bar-mode)
                   (tab-bar-get-buffer-tab buf t))))
    (if tab
        (progn
          (if-let ((idx (alist-get 'index tab)))
              (tab-bar-select-tab (1+ idx))
            (tab-bar-switch-to-tab (alist-get 'name tab)))
          (when-let ((win (get-buffer-window buf)))
            (select-window win)))
      (switch-to-buffer choice))))

(defun toggle-comment-on-region ()
  "comment or uncomment current line"
  (interactive)
  (comment-or-uncomment-region (region-beginning) (region-end)))

(defun my-reload-current-file ()
  "Reload the current file, discarding unsaved changes."
  (interactive)
  (if (buffer-file-name)
      (revert-buffer t t)
    (message "Current buffer is not visiting a file.")))

(defun my-force-quit-buffer ()
  "Kill the current buffer without saving changes."
  (interactive)
  (kill-buffer (current-buffer)))

(defun my-close-other-windows ()
  "Close all other windows, keeping only the current one."
  (interactive)
  (delete-other-windows))


(defun my-magit-diff-current-file ()
  "Show Magit diff for the current buffer's file."
  (interactive)
  (if (buffer-file-name)
      (magit-diff-working-tree (buffer-file-name))
    (message "Current buffer is not visiting a file.")))

(defun my-magit-stage-current-file ()
  "Stage the current buffer's file using Magit."
  (interactive)
  (if (buffer-file-name)
      (magit-stage-file (buffer-file-name))
    (message "Current buffer is not visiting a file.")))

(defun my-git-revert-current-file ()
  "Revert the current buffer's file to the latest Git version without confirmation."
  (interactive)
  (if (buffer-file-name)
      (if (vc-backend (buffer-file-name))
          (progn
            (vc-revert-file (buffer-file-name))
            (revert-buffer t t)
            (message "Reverted %s to the latest Git version." (file-name-nondirectory (buffer-file-name))))
        (message "File %s is not under version control." (file-name-nondirectory (buffer-file-name))))
    (message "Current buffer is not visiting a file.")))

(defun my-close-window-if-more-than-one ()
  "Close the current window if more than one window is open. Do nothing otherwise."
  (interactive)
  (if (> (length (window-list)) 1)
      (delete-window)
    (message "Only one window open; not closing.")))

(defun my-evil-vnew-buffer ()
  "Prompt for a buffer name and open it in a new vertical split.
If the buffer does not exist, it will be created."
  (interactive)
  (let ((buffer (read-buffer "New vertical split buffer: " (current-buffer) t)))
    (split-window-right)                ; Split the window vertically
    ;; (other-window 1)                    ; Move to the new window
    (switch-to-buffer buffer)))         ; Switch to the specified buffer


(defun copy-buffer-to-clipboard ()
  "Copy the entire buffer content to the system clipboard."
  (interactive)
  (clipboard-kill-ring-save (point-min) (point-max))
  (message "Buffer content copied to clipboard"))

(defun copy-current-file-directory-to-clipboard ()
  "Copy the directory path of the current file to the system clipboard.
Handles paths with whitespace correctly (macOS-safe)."
  (interactive)
  (if buffer-file-name
      (let* ((dir (file-name-directory (buffer-file-name)))
             ;; Quote spaces so it’s safe for shell use too:
             (escaped-dir (replace-regexp-in-string " " "\\\\ " dir)))
        (kill-new escaped-dir)
        (message "Copied directory path: %s" escaped-dir))
    (message "Current buffer is not visiting a file.")))

(use-package evil-escape
  :ensure t
  :after evil
  :config
  (setq-default evil-escape-key-sequence "kj")
  (setq-default evil-escape-delay 0.15)
  (evil-escape-mode 1))

(setq ediff-split-window-function 'split-window-horizontally)
(evil-define-key 'normal 'global (kbd "1") 'evil-end-of-line)
;; (evil-define-key 'normal 'global (kbd "SPC b") 'switch-to-buffer)
(evil-define-key 'normal 'global (kbd "SPC b") #'sk/switch-to-buffer-prioritize-tabs)

;; (evil-define-key 'normal 'global (kbd "SPC p") #'projectile-find-file)
(evil-define-key 'normal 'global (kbd "SPC p") #'sk/projectile-find-file-or-tab)

(evil-define-key 'normal 'global (kbd "C-x q a b") (lambda () (interactive) (desktop-save my-desktop-dir) (save-buffers-kill-terminal)))
(evil-define-key 'normal 'global (kbd "C-x d r") #'desktop-read)
(evil-define-key 'normal 'global (kbd "SPC h") #'sk/toggle-scratch)
(evil-define-key 'normal 'global (kbd "SPC v n") 'my-evil-vnew-buffer)
(evil-define-key 'normal 'global (kbd "SPC w w") 'save-buffer)
;; (evil-define-key 'normal 'global (kbd "SPC SPC b") 'ibuffer)
(evil-define-key 'normal 'global (kbd "SPC SPC b") #'sk/ibuffer-other-tab)
(evil-define-key 'normal 'global (kbd "SPC l") 'evil-window-next)
(evil-define-key 'normal 'global (kbd "C-S-f") 'project-find-regexp)
(evil-define-key 'normal 'global (kbd "C-S-r") 'projectile-replace-regexp-review)
(evil-define-key 'normal 'global (kbd "C-p") 'ido-find-file)
(evil-define-key 'normal 'global (kbd "SPC SPC x") 'execute-extended-command)
(evil-define-key 'normal 'global (kbd "C-k") 'kill-buffer)
(evil-define-key 'normal 'global (kbd "SPC g d") 'my-magit-diff-current-file)
(evil-define-key 'normal 'global (kbd "SPC g r") 'my-git-revert-current-file)
(evil-define-key 'normal 'global (kbd "SPC g w") 'my-magit-stage-current-file)
(evil-define-key 'normal 'global (kbd "SPC g s") 'magit-status)
(evil-define-key 'normal 'global (kbd "SPC r r") 'my-reload-current-file)
(evil-define-key 'normal 'global (kbd "SPC o n") 'my-close-other-windows)
(evil-define-key 'normal 'global (kbd "SPC c b") 'copy-buffer-to-clipboard)


(evil-define-key 'visual 'global  (kbd "C-/") 'comment-or-uncomment-region)
(evil-define-key 'visual 'global (kbd "C-_") 'comment-or-uncomment-region)
(evil-define-key 'normal 'global (kbd "SPC c d") 'copy-current-file-directory-to-clipboard)


(with-eval-after-load 'dired
  (define-key dired-mode-map (kbd "-") #'dired-up-directory))

(add-hook 'rust-mode-hook
          (lambda ()
            (progn
              (require 'evil)
              (evil-define-key 'normal 'rust-mode-map (kbd "SPC r u") 'rust-run)
              (evil-define-key 'normal 'rust-mode-map (kbd "SPC r t") 'rust-test)
              (evil-define-key 'normal 'rust-mode-map (kbd "SPC r c") 'rust-compile)
              (setq indent-tabs-mode nil)
              )))
(evil-define-key 'normal 'global (kbd "SPC e") 
  (lambda ()
    (interactive)
    (dired (message (file-name-directory buffer-file-name)))))

(add-hook 'org-mode-hook
          (lambda ()
            (progn
              (require 'evil)
              (evil-define-key 'normal 'org-mode-map  (kbd "SPC RET") 'org-toggle-checkbox)
              )))

(defun sk/format-buffer-or-elixir-file ()
  "Indent normally, but run mix format for Elixir files."
  (interactive)
  (if (and buffer-file-name
           (member (file-name-extension buffer-file-name) '("ex" "exs")))
      (progn
        (save-buffer)
        (let ((default-directory
               (locate-dominating-file buffer-file-name "mix.exs")))
          (shell-command
           (format "mix format %s"
                   (shell-quote-argument buffer-file-name))))
        (revert-buffer t t t))
    (indent-region (point-min) (point-max))))

(defun my-indent-buffer ()
  "Indent the entire buffer."
  (interactive)
  (indent-region (point-min) (point-max)))

(defvar sk/markdown-html-style
  "body{max-width:650px;margin:3rem auto;padding:0 1rem;
font-family:-apple-system,BlinkMacSystemFont,'Segoe UI',Helvetica,Arial,sans-serif;
line-height:1.7;color:#222}
h1{font-size:2rem;text-align:center}
h2{font-size:1.2rem;margin-top:2.5rem}
p,li{font-size:1.05rem}
blockquote{border-left:2px solid #ddd;margin-left:0;padding-left:1rem;color:#555}
code{font-family:ui-monospace,Menlo,monospace;font-size:.9em}"
  "CSS injected into exported markdown previews.")

(defun sk/markdown--to-html-string ()
  "Convert the current buffer from markdown to an HTML fragment string.
Prefers pandoc; falls back to `markdown-command' if pandoc is absent."
  (let ((src (make-temp-file "sk-md-" nil ".md")))
    (unwind-protect
        (progn
          (write-region (point-min) (point-max) src nil 'quiet)
          (with-temp-buffer
            (if (executable-find "pandoc")
                (call-process "pandoc" src t nil "-f" "markdown" "-t" "html")
              (call-process-shell-command
               (concat (or (bound-and-true-p markdown-command) "markdown")
                       " " (shell-quote-argument src))
               nil t))
            (buffer-string)))
      (delete-file src))))

(defun sk/markdown-to-html-preview ()
  "Render the current markdown buffer to styled HTML and open it in a browser."
  (interactive)
  (let ((out (make-temp-file "sk-md-" nil ".html"))
        (body (sk/markdown--to-html-string)))
    (with-temp-file out
      (insert "<!DOCTYPE html>\n<html><head><meta charset=\"utf-8\">\n<style>"
              sk/markdown-html-style
              "</style></head><body>\n" body "\n</body></html>"))
    (browse-url (concat "file://" out))
    (message "Preview: %s" out)))

(defun sk/markdown-copy-as-rich-text ()
  "Copy the current markdown buffer to the clipboard as formatted rich text.
Paste directly into LinkedIn, Google Docs, or any rich-text editor.
macOS only: uses textutil and pbcopy."
  (interactive)
  (unless (eq system-type 'darwin)
    (user-error "sk/markdown-copy-as-rich-text requires macOS"))
  (unless (executable-find "pandoc")
    (user-error "pandoc not found: brew install pandoc"))
  (let ((html (sk/markdown--to-html-string)))
    (with-temp-buffer
      (insert html)
      (shell-command-on-region
       (point-min) (point-max)
       "textutil -stdin -format html -convert rtf -stdout | pbcopy -Prefer rtf"
       nil t))
    (message "Copied as rich text.")))

(defun sk/terminal ()
  "Open a terminal in a window below."
  (interactive)
  (let ((default-directory
         (or (and buffer-file-name
                  (file-name-directory buffer-file-name))
             default-directory)))
    (split-window-below)
    (other-window 1)
    (ansi-term "/bin/zsh")))

(defun sk/term-quit ()
  "Kill terminal buffer and close its window."
  (interactive)
  (let ((buffer (current-buffer)))
    (when (> (length (window-list)) 1)
      (delete-window))
    (kill-buffer buffer)))

(defun sk/elixir-test-in-bottom-split ()
  "Run the Elixir test suite in a bottom split, reusing it if already open."
  (interactive)
  (let ((project-root (locate-dominating-file default-directory "mix.exs")))
    (if (not project-root)
        (message "Could not find mix.exs")
      (let* ((buf-name "*elixir-test*")
             (existing-buf (get-buffer buf-name))
             (existing-win (and existing-buf (get-buffer-window existing-buf))))
        (cond
         (existing-win
          (select-window existing-win))
         (t
          (select-window (split-window-below))))
        (let ((default-directory project-root))
          (if (and existing-buf (get-buffer-process existing-buf))
              (switch-to-buffer existing-buf)
            (ansi-term "/bin/zsh" "elixir-test"))
          (term-send-raw-string "MIX_ENV=test mix test\n"))))))

(evil-define-key 'normal 'global (kbd "SPC m p") 'sk/markdown-to-html-preview)
(evil-define-key 'normal 'global (kbd "SPC m c") 'sk/markdown-copy-as-rich-text)

(evil-define-key 'normal 'elixir-mode-map
  (kbd "C-c C-c")
  #'sk/elixir-test-in-bottom-split)

(evil-define-key 'visual 'global (kbd "C-c") 'evil-normal-state)
(evil-define-key 'visual 'global (kbd "1") 'evil-end-of-line)
(evil-define-key 'normal 'global (kbd "SPC SPC v") 'evil-visual-line)
(evil-define-key 'normal 'global (kbd "SPC ;") #'sk/terminal)

(evil-define-key 'normal 'global (kbd "SPC =") 'sk/format-buffer-or-elixir-file)

(with-eval-after-load 'term
  (define-key term-raw-map (kbd "C-o")
              (lambda ()
                (interactive)
                (other-window -1))))


(with-eval-after-load 'term
  (define-key term-raw-map (kbd "C-q") #'sk/term-quit))


(defun sk/kill-buffer-and-close-tab ()
  "Close the current window or tab without killing its buffer."
  (interactive)
  (cond
   ;; Multiple windows: close the current window.
   ((> (length (window-list)) 1)
    (delete-window))

   ;; Multiple tabs: close the current tab.
   ((and tab-bar-mode
         (> (length (tab-bar-tabs)) 1))
    (tab-close))

   ;; Last tab: disable tab-bar-mode.
   (tab-bar-mode
    (tab-bar-mode -1))

   ;; Otherwise: switch away from the current buffer.
   (t
    (switch-to-buffer (other-buffer (current-buffer) t)))))

(defun sk/tab-new-dired ()
  "Open a new tab showing Dired for the current buffer's directory."
  (interactive)
  (let ((dir (or (and buffer-file-name (file-name-directory buffer-file-name))
                 default-directory)))
    (tab-new)
    (dired dir)))

(add-hook 'rust-mode-hook #'aggressive-indent-mode)
(add-hook 'rust-mode-hook
          (lambda () (setq indent-tabs-mode nil)))

(add-hook 'rust-mode-hook
          (lambda ()
            (progn
              (require 'evil)
              (evil-define-key 'normal 'rust-mode-map  (kbd "SPC r r") 'rust-run))))

(evil-define-key 'normal 'global (kbd "t p") #'tab-bar-switch-to-prev-tab)
(evil-define-key 'normal 'global (kbd "t n") #'tab-bar-switch-to-next-tab)
(evil-define-key 'normal 'global (kbd "SPC t") #'sk/tab-new-dired)
(evil-define-key 'normal 'global (kbd "C-x ,") #'rename-buffer)
(evil-define-key 'normal 'global (kbd "SPC o t") #'tab-bar-mode)
(evil-define-key 'normal 'global (kbd "SPC q") #'sk/kill-buffer-and-close-tab)
(evil-define-key 'normal 'global (kbd "SPC v i") #'sk/open-evil-custom)


;; Smooth, Neovim-like animated scrolling.
(pixel-scroll-precision-mode 1)
(setq pixel-scroll-precision-interpolate-page t)

