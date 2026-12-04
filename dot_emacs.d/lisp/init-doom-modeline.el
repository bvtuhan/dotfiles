;;; init-doom-modeline.el --- Custom doom-modeline setup -*- lexical-binding: t -*-

(use-package doom-modeline
  :ensure t
  :defer t
  :hook ((doom-modeline-mode . size-indication-mode)
         (doom-modeline-mode . column-number-mode))
  :init
  (run-with-idle-timer 0.05 nil (lambda () (doom-modeline-mode 1)))
  (unless after-init-time
    (setq-default mode-line-format nil))
  (setq projectile-dynamic-mode-line nil)
  (setq doom-modeline-bar-width 3
        doom-modeline-github nil
        doom-modeline-mu4e nil
        doom-modeline-persp-name nil
        doom-modeline-minor-modes nil
        doom-modeline-major-mode-icon nil
        doom-modeline-check 'simple
        doom-modeline-buffer-file-name-style 'relative-from-project
        doom-modeline-buffer-encoding 'nondefault
        doom-modeline-default-eol-type
        (if (memq system-type '(windows-nt ms-dos cygwin))
            1
          0)
        doom-modeline-icon nil)
  :config
  (setq inhibit-compacting-font-caches t)
  (add-to-list 'doom-modeline-mode-alist '(dashboard-mode . dashboard))
  (doom-modeline-def-modeline 'my-line
    '(bar modals matches buffer-info buffer-position selection-info)
    '(buffer-encoding lsp major-mode process vcs check))
  (doom-modeline-set-modeline 'my-line 'default))

(provide 'init-doom-modeline)
;;; init-doom-modeline.el ends here
