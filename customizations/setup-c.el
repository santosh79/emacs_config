;;; -*- lexical-binding: t; -*-
(add-hook 'c-mode-hook
          (lambda ()
            (setq c-basic-offset 8)
            (setq indent-tabs-mode nil)))
