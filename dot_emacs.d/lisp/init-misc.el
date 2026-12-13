;;; init-misc.el --- Random stuff -*- lexical-binding: t; -*-

;;; Commentary:

;;; Code:

(use-package copilot
  :bind (:map copilot-completion-map
              ("<tab>"   . copilot-accept-completion)
              ("TAB"     . copilot-accept-completion)
              ("C-TAB"   . copilot-accept-completion-by-word)
              ("C-<tab>" . copilot-accept-completion-by-word))
  :config
  (defun copilot--infer-indentation-offset ()
    (or (bound-and-true-p tab-width) 4)))

(use-package autoinsert
  :ensure nil
  :defer t
  :hook (find-file . auto-insert)
  :config
  (setq auto-insert-query nil)
  (defun my/title-from-file-name (file-name)
    (string-join
     (mapcar #'capitalize
             (split-string
              (file-name-sans-extension file-name)
              "[-_]+" t))
     " "))
  (define-auto-insert
    "\\.org\\'"
    (lambda ()
      (let* ((file-name (file-name-nondirectory buffer-file-name))
             (title (my/title-from-file-name file-name)))
        (insert
         "#+TITLE: " title "\n"
         "#+AUTHOR:    bvtuhan\n"
         "#+EMAIL:     jjackson.stormm@gmail.com\n"
         "#+SUBTITLE: \n"
         "#+DESCRIPTION: \n"
         ;; "#+DATE: {{{time(%Y-%m-%d)}}}\n" Hugo does not support dynamic date insertion
         "#+DATE: 20YY-MM-DD \n"
         "#+LANGUAGE: en \n"
         "#+DRAFT: false\n"
         "#+TAGS[]: \n"
         "#+CATEGORIES[]: \n"
         "#+WEIGHT: 10\n"
         "#+SLUG: \n"
         "#+aliases[]: \n"
         "#+aliases[]:\n"
         "#+unlisted: true\n"
         "#+password: \n"
         "#+bibliography: references.bib\n\n\n"
         "* References\n"
         "#+print_bibliography:"))))

  (define-auto-insert
    "\\.el\\'"
    (lambda ()
      (let* ((file-name (file-name-nondirectory buffer-file-name))
             (feature-name (file-name-sans-extension file-name)))
        (insert
         ";;; " file-name " --- Description -*- lexical-binding: t; -*-\n\n"
         ";;; Commentary:\n\n"
         ";;; Code:\n\n"
         "\n"
         "(provide '" feature-name ")\n"
         ";;; " file-name " ends here\n")))))

(use-package ace-window
  :defer t
  :commands (ace-window))

;; formatter
(add-hook 'before-save-hook #'delete-trailing-whitespace)
(use-package apheleia
  :ensure t
  :defer t
  :init
  (defun my/enable-apheleia-once ()
    "Enable `apheleia-global-mode' when the first file is opened."
    (remove-hook 'find-file-hook #'my/enable-apheleia-once)
    (apheleia-global-mode 1))
  (add-hook 'find-file-hook #'my/enable-apheleia-once)
  :config
  (setf (alist-get 'clang-format apheleia-formatters)
        '("clang-format" "--style={BasedOnStyle: LLVM, IndentWidth: 4, TabWidth: 4, UseTab: Never}"))
  (add-hook 'TeX-mode-hook (lambda () (apheleia-mode -1)))
  (add-hook 'LaTeX-mode-hook (lambda () (apheleia-mode -1))))

(use-package pdf-tools
  :if (display-graphic-p)
  :mode ("\\.pdf\\'" . pdf-view-mode)
  :magic ("%PDF" . pdf-view-mode)
  :defer t
  :config
  (setq-default pdf-view-display-size 'fit-page)
  (setq pdf-view-use-scaling t
        pdf-view-use-imagemagick nil)
  (pdf-tools-install :no-query))

(use-package centaur-tabs
  :ensure t
  :defer t
  :init
  (run-with-idle-timer 0.05 nil (lambda () (centaur-tabs-mode 1)))
  :config
  (setq centaur-tabs-style "bar"
        centaur-tabs-height 32
        centaur-tabs-set-icons t
        centaur-tabs-set-modified-marker t
        centaur-tabs-show-navigation-buttons t)
  :hook
  (dired-sidebar-mode . centaur-tabs-local-mode)
  :bind
  (:map evil-window-map
        ("h" . centaur-tabs-backward)
        ("l" . centaur-tabs-forward)))

(provide 'init-misc)
;;; init-misc.el ends here
