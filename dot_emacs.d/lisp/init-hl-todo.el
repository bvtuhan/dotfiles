;;; init-hl-todo.el --- Custom hl-todo setup -*- lexical-binding: t -*-

(use-package hl-todo
  :hook ((prog-mode . hl-todo-mode)
         (markdown-mode . hl-todo-mode)
         (org-mode . hl-todo-mode)
         (LaTeX-mode . hl-todo-mode))
  :config
  (setq hl-todo-highlight-punctuation ":"
        hl-todo-keyword-faces
        `(
          ("QUESTION" font-lock-function-name-face bold)
          ("ASSUMPTION" font-lock-variable-name-face bold)
          ("THEOREM" font-lock-variable-name-face bold)
          ("GOAL"  font-lock-builtin-face)
          ("PROOF" font-lock-builtin-face bold)
          ("MOTIVATION" font-lock-builtin-face bold)
          ("TERM" font-lock-type-face bold)
          ("DEFINITION" font-lock-type-face bold)
          ("TODO" warning bold)
          ("MEMORIZE" warning bold)
          ("NOTSURE" warning bold)
          ("GOOD" success bold)
          ("SOLUTION" success bold)
          ("ANSWER" success)
          ("NOTE" font-lock-string-face bold)
          ("XXX" font-lock-constant-face bold)
          ("HACK" font-lock-constant-face bold)
          ("CONCLUSION" font-lock-constant-face bold)
          ("DEPRECATED" font-lock-doc-face bold)
          ("DELETEME" error bold)
          ("PROBLEM" error bold)
          ("BAD" error bold)
          ("BUG" error bold)
          ("FIXME" error bold))))

(provide 'init-hl-todo)
;;; init-hl-todo.el ends here
