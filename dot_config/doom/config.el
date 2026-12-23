;;; $DOOMDIR/config.el -*- lexical-binding: t; -*-

(setq doom-theme 'yellowbeans)

(setq shell-file-name (executable-find "bash"))
(setq-default explicit-shell-file-name "/bin/fish")

(setq doom-font
      (font-spec :family "Iosevka Fixed" :size 24))

(setq display-line-numbers-type 'relative)

(blink-cursor-mode -1)

(setq evil-insert-state-cursor 'box)

(setq make-backup-files nil
      create-lockfiles nil
      initial-scratch-message ""
      initial-major-mode 'text-mode
      find-file-visit-truename t
      ring-bell-function #'ignore
      suggest-key-bindings nil
      select-enable-clipboard t
      echo-keystrokes 0.1
      kill-do-not-save-duplicates t
      auto-save-default t)

(setq-default indent-tabs-mode nil
              tab-width 4
              fill-column 70
              word-wrap t
              truncate-lines t)

(after! cc-mode
  (setq c-default-style "linux"
        c-basic-offset 4))

(after! c-ts-mode
  (setq c-ts-mode-indent-style 'linux
        c-ts-mode-indent-offset 4))

(setq-default bidi-display-reordering 'left-to-right
              bidi-paragraph-direction 'left-to-right)

(setq bidi-inhibit-bpa t)

(setq fast-but-imprecise-scrolling nil
      auto-window-vscroll nil
      scroll-conservatively 101
      scroll-margin 0
      cursor-in-non-selected-windows nil
      highlight-nonselected-windows nil
      redisplay-skip-fontification-on-input nil
      jit-lock-defer-time nil
      idle-update-delay 1.0
      inhibit-compacting-font-caches t)

(setq vc-handled-backends '(Git)
      auto-revert-check-vc-info nil)

(add-hook 'before-save-hook #'delete-trailing-whitespace)

(setq electric-pair-delete-adjacent-pairs t
      show-paren-delay 0
      electric-pair-inhibit-predicate
      (lambda (char)
        (or (minibufferp)
            (electric-pair-default-inhibit char))))
(electric-pair-mode 1)

;; == keybindings ==
(defun custom/open-eshell-horizontal ()
  (interactive)
  (split-window-below)
  (other-window 1)
  (eshell))

(defun custom/switch-to-scratch-buffer ()
  (interactive)
  (split-window-right)
  (other-window 1)
  (switch-to-buffer (get-buffer-create "*scratch*")))

(setq which-key-idle-delay 0.3)
(map! "M-m" #'shell-command
      "C-/" #'comment-dwim
      "C-=" #'text-scale-increase
      "C--" #'text-scale-decrease)
(map! :m "K" #'eldoc-doc-buffer
      :m "?" #'consult-line)
(map! :leader
      :desc "Open eshell below" "/" #'custom/open-eshell-horizontal
      :desc "Open scratch buffer" "x" #'custom/switch-to-scratch-buffer)
(after! evil
  (map! :map evil-window-map
        "a"   #'ace-window
        "w"   #'ace-window
        "C-w" #'ace-window
        "h"   #'centaur-tabs-backward
        "l"   #'centaur-tabs-forward))


(after! centaur-tabs
  (setq centaur-tabs-style "bar"
        centaur-tabs-height 32
        centaur-tabs-set-icons t
        centaur-tabs-set-modified-marker t
        centaur-tabs-show-navigation-buttons t))

;; Disable diff-hl-dired-mode (Dirvish already provides vc-state, and
;; diff-hl-dired leaks processes/pipes on Emacs 31 with dired-sidebar).
(remove-hook 'dired-mode-hook #'+vc-gutter-enable-maybe-h)

;; == package configurations ==

(setq doom-modeline-icon nil)
(after! doom-modeline
  (doom-modeline-def-modeline 'my-line
    '(bar modals matches buffer-info buffer-position selection-info)
    '(buffer-encoding major-mode process vcs))
  (doom-modeline-set-modeline 'my-line 'default))

(use-package! copilot
  :defer t
  :bind (:map copilot-completion-map
              ("<tab>"   . copilot-accept-completion)
              ("TAB"     . copilot-accept-completion)
              ("C-TAB"   . copilot-accept-completion-by-word)
              ("C-<tab>" . copilot-accept-completion-by-word))
  :config
  (defun copilot--infer-indentation-offset ()
    (or (bound-and-true-p tab-width) 4)))

(after! corfu
  (setq corfu-cycle t
        corfu-auto t
        corfu-auto-prefix 2
        corfu-auto-delay 0.1
        corfu-quit-at-boundary t
        corfu-quit-no-match t
        corfu-preview-current nil
        corfu-preselect 'prompt))

(after! corfu-popupinfo
  (setq corfu-popupinfo-delay '(0.25 . 0.1)
        corfu-popupinfo-hide nil))

(after! vertico
  (setq vertico-resize nil
        vertico-count 17
        vertico-cycle t)

  (map! :map vertico-map
        "C-j" #'vertico-next
        "C-k" #'vertico-previous))

(after! cape
  (setq cape-dabbrev-buffer-function #'current-buffer))

(after! hl-todo
  (setq hl-todo-highlight-punctuation ":"
        hl-todo-keyword-faces
        '(("NOTSURE"     warning bold)
          ("TODO" warning bold)
          ("NOTE"        font-lock-string-face bold)
          ("HACK"        font-lock-constant-face bold)
          ("DEPRECATED"  font-lock-doc-face bold)
          ("DELETEME"    error bold)
          ("BAD"         error bold)
          ("BUG"         error bold)
          ("FIXME"       error bold))))

(after! eshell
  (map! :map eshell-mode-map
        :i "RET"      #'eshell-send-input
        :i "<return>" #'eshell-send-input))

(after! flycheck
  (advice-add #'flycheck--report-no-checker :override #'ignore)
  (map! :map flycheck-mode-map
        "M-n" #'flycheck-next-error
        "M-N" #'flycheck-previous-error))

(after! flyspell
  (setq flyspell-prog-text-faces
        (append flyspell-prog-text-faces
                '(eglot-semantic-comment
                  eglot-semantic-string
                  eglot-semantic-documentation)))
  ;; FIX: Eglot's `add-face-text-property' turns the `face' property into a
  ;; list (e.g. `(eglot-semantic-comment font-lock-comment-face)'), which makes
  ;; Emacs's `memq' check in `flyspell-generic-progmode-verify' always return nil.
  (defadvice! +flyspell--progmode-verify-face-list-a ()
    :override #'flyspell-generic-progmode-verify
    (cl-flet ((has-prog-face (pos)
                (let ((faces (ensure-list (get-text-property pos 'face))))
                  (cl-some (lambda (f) (memq f flyspell-prog-text-faces)) faces))))
      (or (has-prog-face (point))
          (and (not (eql (point) (point-min)))
               (has-prog-face (1- (point))))))))

;; == quiet non-error logs ==
(setq warning-minimum-level :error
      warning-minimum-log-level :error
      yas-verbosity 1)
(byte-compile-disable-warning 'obsolete)

(after! ispell
  (setq ispell-quietly t)
  (defadvice! +ispell--silence-init-a (fn &rest args)
    :around #'ispell-init-process
    (let ((inhibit-message t)
          (message-log-max nil))
      (apply fn args))))

(after! eglot
  (setq eglot-report-progress nil)
  (advice-add #'eglot--message :override #'ignore))

(use-package! dired-sidebar
  :commands (dired-sidebar-toggle-sidebar
             dired-sidebar-show-sidebar)
  :init
  (map! "C-x C-n" #'dired-sidebar-toggle-sidebar)
  (add-hook 'dired-sidebar-mode-hook
            (lambda ()
              (unless (file-remote-p default-directory)
                (auto-revert-mode 1))))
  :config
  (setq dired-sidebar-toggle-hidden-commands
        '(toggle-window-split rotate-windows)
        dired-sidebar-subtree-line-prefix "__"
        dired-sidebar-use-term-integration nil
        dired-sidebar-use-custom-font t
        dired-sidebar-no-delete-other-windows t)
  (advice-remove 'balance-windows
                 #'dired-sidebar-advice-hide-temporarily)
  (map! :map dired-sidebar-mode-map
        :n "l"   #'dired-sidebar-find-file
        :n "h"   #'dired-sidebar-up-directory
        :n "RET" #'dired-sidebar-find-file))
