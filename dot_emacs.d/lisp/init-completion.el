;;; init-completion.el --- Custom completion setup -*- lexical-binding: t -*-

;; Notes
;; We are using Corfu + Cape + CAPF (all my homies hate `company')
;; Main completion hook is:
;; `(add-hook 'completion-at-point-functions #'X-complete-at-point DEPTH(t/nil) LOCAL(t/nil))'
;; Some languages like common-lisp and clojure provide at-point completion without
;; any lsp requirement. You can directly hook `completion-at-point-functions' within
;; the corresponding package. For instance (see `init-langs.el'):
;; (use-package cider
;;   :ensure t
;;   :after clojure-ts-mode
;;   :hook ((clojure-ts-mode . cider-mode)
;;          (cider-mode . eldoc-mode)
;;          (cider-mode . (lambda ()
;;                          (add-hook 'completion-at-point-functions
;;                                    #'cider-complete-at-point
;;                                    nil
;;                                    t)))
;;          (cider-repl-mode . eldoc-mode))

(use-package electric
  :ensure nil
  :defer t
  :init
  (run-with-idle-timer 0.1 nil (lambda () (electric-pair-mode 1)))
  :custom
  (electric-pair-delete-adjacent-pairs t)
  (show-paren-delay 0)
  (electric-pair-inhibit-predicate
   (lambda (char)
     (or (minibufferp)
         (electric-pair-default-inhibit char)))))


(use-package yasnippet
  :defer t
  :init
  (defun my/yas-minor-mode-if-file ()
    "Enable `yas-minor-mode' in programming or file-visiting buffers."
    (when (or buffer-file-name (derived-mode-p 'prog-mode))
      (yas-minor-mode 1)))
  (dolist (hook '(prog-mode-hook text-mode-hook conf-mode-hook))
    (add-hook hook #'my/yas-minor-mode-if-file)))

(use-package yasnippet-snippets
  :after yasnippet)

(use-package vertico
  :defer t
  :init
  (defun my/enable-vertico-once (orig-fn &rest args)
    "Enable `vertico-mode' on first `completing-read' invocation."
    (advice-remove 'completing-read-default #'my/enable-vertico-once)
    (advice-remove 'completing-read-multiple #'my/enable-vertico-once)
    (vertico-mode 1)
    (apply #'vertico--advice orig-fn args))
  (advice-add 'completing-read-default :around #'my/enable-vertico-once)
  (advice-add 'completing-read-multiple :around #'my/enable-vertico-once)
  :bind
  (:map vertico-map
        ("C-j" . vertico-next)
        ("C-k" . vertico-previous))
  :custom
  (vertico-resize nil)
  (vertico-count 17)
  (vertico-cycle t)
  :config
  (require 'vertico-directory)
  (define-key vertico-map (kbd "DEL") #'vertico-directory-delete-char)
  (define-key vertico-map (kbd "<backspace>") #'vertico-directory-delete-char)
  (define-key vertico-map (kbd "M-DEL") #'vertico-directory-delete-word)
  (add-hook 'rfn-eshadow-update-overlay-hook #'vertico-directory-tidy))

(use-package savehist
  :ensure nil
  :defer t
  :init
  (run-with-idle-timer 0.3 nil (lambda () (savehist-mode 1))))

(use-package marginalia
  :ensure t
  :defer t
  :hook (vertico-mode . marginalia-mode))

;; keybindings are defined in `init-general.el'
(use-package consult
  :defer t)

(use-package corfu
  :defer t
  :custom
  (corfu-cycle t)
  (corfu-auto t)
  (corfu-auto-prefix 2)
  (corfu-auto-delay 0.1)
  (corfu-quit-at-boundary t)
  (corfu-quit-no-match t)
  (corfu-preview-current nil)
  (corfu-preselect 'prompt)
  :init
  (defun my/enable-corfu-once ()
    "Enable `global-corfu-mode' on first file open or insert."
    (remove-hook 'find-file-hook #'my/enable-corfu-once)
    (remove-hook 'evil-insert-state-entry-hook #'my/enable-corfu-once)
    (global-corfu-mode 1))
  (add-hook 'find-file-hook #'my/enable-corfu-once)
  (add-hook 'evil-insert-state-entry-hook #'my/enable-corfu-once))

;; supress the look message log
(use-package ispell
  :ensure nil
  :defer t
  :config
  (advice-add
   #'ispell-lookup-words
   :around
   (lambda (orig-fun &rest args)
     (let ((inhibit-message t)
           (message-log-max nil))
       (apply orig-fun args)))))

(use-package corfu-popupinfo
  :after corfu
  :ensure nil
  :hook (corfu-mode . corfu-popupinfo-mode)
  :custom
  (corfu-popupinfo-delay '(0.25 . 0.1))
  (corfu-popupinfo-hide nil))

(use-package corfu-terminal
  :if (and (not (display-graphic-p)) (version< emacs-version "31"))
  :ensure t
  :config
  (corfu-terminal-mode))

;; for some reason, this will stay within this file
(use-package eshell
  :ensure nil
  :defer t
  :hook
  (eshell-mode . corfu-mode)
  :custom
  (eshell-scroll-to-bottom-on-input 'all)
  (eshell-scroll-to-bottom-on-output 'all)
  (eshell-kill-processes-on-exit t)
  (eshell-hist-ignoredups t)
  (eshell-history-size 10000)
  (eshell-glob-case-insensitive t)
  (eshell-error-if-no-glob t)
  ;; copied from doom
  (eshell-highlight-prompt nil)
  (eshell-prompt-regexp "^.* λ ")
  ;; copied from doom
  (eshell-banner-message
   '(concat
     (propertize
      (format " %s " (buffer-name))
      'face 'mode-line-highlight)
     " "
     (propertize
      (current-time-string)
      'face 'font-lock-keyword-face)
     "\n"))

  :config
  ;; copied from doom
  (defun eshell-prompt ()
    (concat
     (unless (bobp) "\n")
     (propertize
      (abbreviate-file-name (eshell/pwd))
      'face 'font-lock-constant-face)
     (propertize
      " λ"
      'face (if (zerop (or eshell-last-command-status 0))
                'success
              'error))
     " "))
  (setq eshell-prompt-function #'eshell-prompt)
  (with-eval-after-load 'evil
    (evil-define-key 'insert eshell-mode-map
      (kbd "RET") #'eshell-send-input
      (kbd "<return>") #'eshell-send-input)))


;;             UI
;;              │
;;            Corfu
;;              │
;;              ▼
;; completion-at-point-functions
;;              │
;;    ┌─────────┼──────────┐
;;    ▼         ▼          ▼
;;  Eglot    cape-file  cape-dabbrev
;;    │
;;    ▼
;;   LSP
;; completion-at-point-functions
(use-package cape
  :defer t
  :custom
  (cape-dabbrev-buffer-function #'current-buffer)
  :init
  (defun custom/latex-completion-setup ()
    (add-hook 'completion-at-point-functions #'cape-file 80 t)
    (add-hook 'completion-at-point-functions #'cape-tex 90 t))

  (defun custom/prog-completion-setup ()
    (add-hook 'completion-at-point-functions #'cape-file 80 t)
    (add-hook 'completion-at-point-functions #'cape-dabbrev 90 t))

  (defun custom/sly-completion-setup ()
    (setq-local completion-at-point-functions
                (list
                 #'sly-complete-filename-maybe
                 (cape-capf-super
                  #'sly-complete-symbol
                  #'cape-dabbrev))))

  (add-hook 'LaTeX-mode-hook #'custom/latex-completion-setup)
  (add-hook 'prog-mode-hook #'custom/prog-completion-setup)
  (add-hook 'sly-mode-hook #'custom/sly-completion-setup t))

(use-package orderless
  :defer t
  :custom
  (completion-styles '(orderless basic))
  (completion-category-defaults nil)
  (completion-category-overrides
   '((file (styles partial-completion)))))

(provide 'init-completion)
;;; init-completion.el ends here
