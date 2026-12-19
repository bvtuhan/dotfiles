;;; init-org.el --- Custom org setup -*- lexical-binding: t -*-

;; this is only for `rustic-babel'
(use-package rustic
  :ensure t
  :defer t
  :init
  (setq rustic-lsp-client nil))

(use-package org
  :ensure nil
  :defer t

  :hook ((org-mode . (lambda ()
                       (setq-local fill-column 70
                                   auto-window-vscroll t)
                       (auto-fill-mode 1)))
         (org-mode . hl-todo-mode)
         (org-mode . visual-line-mode))
  :bind
  (:map org-mode-map
        ("C-c l" . org-store-link))
  :custom
  (org-directory "~/org/")
  (org-agenda-files '("~/org/"))
  (org-default-notes-file "~/org/notes.org")
  (org-indirect-buffer-display 'current-window)
  (org-enforce-todo-dependencies t)
  (org-fontify-done-headline t)
  (org-fontify-quote-and-verse-blocks t)
  (org-fontify-whole-heading-line t)
  (org-hide-leading-stars t)
  (org-startup-indented t)
  (org-startup-folded nil)
  (org-tags-column 0)
  (org-image-actual-width nil)
  (org-refile-targets '((nil :maxlevel . 3)
                        (org-agenda-files :maxlevel . 3)))
  (org-refile-use-outline-path 'file)
  (org-outline-path-complete-in-steps nil)

  :config
  (defun fragtog/render-all ()
    (interactive)
    (require 'org-fragtog)
    (if (bound-and-true-p org-fragtog-mode)
        (progn
          (org-fragtog-mode -1)
          (org-clear-latex-preview (point-min) (point-max))
          (message "org-fragtog disabled"))
      (org-fragtog-mode 1)
      (org-latex-preview '(16))
      (message "org-fragtog enabled")))

  (define-key org-mode-map (kbd "C-c p") #'fragtog/render-all)

  (require 'org-tempo)
  (require 'oc-csl)
  (require 'rustic-babel)

  (setq org-preview-latex-default-process 'dvisvgm)
  (setq org-format-latex-header
        "\\documentclass{article}
        \\usepackage[usenames]{color}
        \\usepackage{amsmath}
        \\usepackage{amssymb}
        \\pagestyle{empty}")

  (setq org-agenda-span 10
        org-return-follows-link t
        org-src-tab-acts-natively t
        org-src-preserve-indentation t
        org-export-with-smart-quotes t
        org-edit-src-content-indentation 0
        org-confirm-babel-evaluate nil
        org-src-window-setup 'current-window
        org-startup-with-inline-images t)
  (setq org-format-latex-options
        (plist-put org-format-latex-options :scale 1.5))
  (setq org-latex-listings 'minted
        org-latex-packages-alist '(("" "minted"))
        org-latex-src-block-backend 'minted
        ;; do not set the global compiler to LuaLaTeX
        ;; as this makes org-fragtog to crash
        ;; org-latex-compiler "lualatex"
        org-latex-pdf-process
        '("latexmk -pdflua -interaction=nonstopmode -shell-escape -bibtex %f")
        org-cite-export-processors '((latex biblatex)))
  ;;  Use these only if you are using pdfLaTeX to compile:
  ;;  \\usepackage[utf8]{inputenc}
  ;;  \\usepackage[T1]{fontenc}
  (with-eval-after-load 'ox-latex
    (setq org-latex-classes
          (assoc-delete-all "lua-article" org-latex-classes))
    (add-to-list
     'org-latex-classes
     '("lua-article"
       "\\documentclass[11pt,a4paper]{article}

% fonts and language
\\usepackage{fontspec}
\\usepackage[english]{babel}
\\setmainfont{TeX Gyre Pagella}
\\usepackage{microtype}

% page layout and paragraph formatting
\\usepackage[margin=1.1in]{geometry}
\\usepackage[skip=0.6em,indent=0pt]{parskip}
\\usepackage{ragged2e}
\\AtBeginDocument{\\RaggedRight}
\\linespread{1.1}

% colors
\\usepackage[table]{xcolor}
\\definecolor{bg}{rgb}{0.95,0.95,0.95}

% graphics and figures
\\usepackage{graphicx}
\\usepackage{float}
\\usepackage{wrapfig}
\\usepackage{rotating}
\\usepackage{subcaption}

% tables
\\usepackage{longtable}
\\usepackage{arydshln}

% mathematics and symbols
\\usepackage{amsmath}
\\usepackage{amssymb}
\\usepackage{textcomp}
\\usepackage{marvosym}
\\usepackage{wasysym}

% algorithms
\\usepackage{algorithm}

% text formatting
\\usepackage[normalem]{ulem}
\\usepackage[inline]{enumitem}
\\usepackage{csquotes}

% tikZ
\\usepackage{tikz}
\\usetikzlibrary{shapes,arrows,automata,quotes}

% custom commands
\\newcommand{\\point}[1]{\\noindent\\textbf{#1}}

% typography
\\tolerance=1000

% org export packages
[NO-DEFAULT-PACKAGES]
[PACKAGES]

% hyperlinks
\\usepackage{hyperref}
\\hypersetup{hidelinks}

[EXTRA]"
       ("\\section{%s}" . "\\section*{%s}")
       ("\\subsection{%s}" . "\\subsection*{%s}")
       ("\\subsubsection{%s}" . "\\subsubsection*{%s}")
       ("\\paragraph{%s}" . "\\paragraph*{%s}"))))

  (setq org-todo-keyword-faces
        '(("[-]"  . warning)
          ("STRT" . warning)
          ("[?]"  . warning)
          ("WAIT" . warning)
          ("HOLD" . warning)
          ("PROJ" . font-lock-doc-face)
          ("NO"   . error)
          ("KILL" . error)))

  (org-babel-do-load-languages
   'org-babel-load-languages
   '((emacs-lisp . t)
     (python . t)
     (C . t)
     (shell . t)))

  (dolist (abbrev '(("github"    . "https://github.com/%s")
                    ("youtube"   . "https://youtube.com/watch?v=%s")
                    ("google"    . "https://google.com/search?q=%s")
                    ("wikipedia" . "https://en.wikipedia.org/wiki/%s")))
    (add-to-list 'org-link-abbrev-alist abbrev)))

(use-package org-eldoc
  :ensure org-contrib
  :after org
  :hook ((org-mode . org-eldoc-load)
         (org-mode . eldoc-mode))
  :init
  (setq org-eldoc-breadcrumb-separator " → "))

(use-package evil-org
  :after org
  :hook ((org-mode . evil-org-mode)
         (evil-org-mode . evil-normalize-keymaps)))

(use-package org-download
  :ensure t
  :after org
  :hook (org-mode . org-download-enable)
  :bind (:map org-mode-map ("C-M-v" . org-download-clipboard))
  :config
  (setq-default org-download-image-dir "./images"))

(use-package org-fragtog
  :ensure t
  :defer t
  :after org
  :config
  (setq org-preview-latex-image-directory
        (expand-file-name "org-latex-preview/" temporary-file-directory)))

(use-package org-noter
  :defer t
  :after (pdf-view)
  :commands (org-noter org-noter-insert-note)
  :bind (:map pdf-view-mode-map
              ("C-c n i" . org-noter-insert-note))
  :config
  (with-eval-after-load 'evil
    (evil-define-key 'normal pdf-view-mode-map
      (kbd "i") #'org-noter-insert-note)))

(use-package uniline
  :ensure t
  :defer t
  :after org
  :bind (:map org-mode-map ("C-c u" . uniline-mode))
  :init
  (setq uniline-key-insert '("C-;")))

(use-package pixel-scroll
  :ensure nil
  :defer t
  :init
  (with-eval-after-load 'org
    (pixel-scroll-precision-mode 1)))

(use-package org-draw
  :ensure nil
  :load-path "org-draw"
  :defer t
  :after org
  :commands (org-draw org-draw-edit org-draw-setup org-draw-server-start org-draw-server-stop)
  :bind (:map org-mode-map
              ("C-c d d" . org-draw)
              ("C-c d e" . org-draw-edit)
              ("C-c d s" . org-draw-setup)
              ("C-c d c" . org-draw-duplicate))
  :config
  (setq org-draw-directory "images")
  (setq org-draw-insert-attr-width 600)
  :custom
  (org-draw-web-canvas-file
   (expand-file-name "org-draw/canvas.html"
                     user-emacs-directory)))

;; custom scripts

(defun org-draw-duplicate ()
  "Duplicate the org-draw illustration at point and edit the copy."
  (interactive)
  (require 'org-draw)
  (let ((info (org-draw-dwim-at-point)))
    (unless (eq (car info) :edit)
      (user-error "No editable org-draw illustration at point"))
    (let* ((source (nth 1 info))
           (directory (file-name-directory source))
           (name (concat
                  (format-time-string "fig-%Y%m%d-%H%M%S")
                  "-"
                  (substring (org-draw-generate-id) 0 8)
                  ".png"))
           (target (expand-file-name name directory)))
      (copy-file source target)
      (end-of-line)
      (newline)
      (let ((start (point)))
        (insert
         (org-link-make-string
          (concat "file:"
                  (file-relative-name target
                                      (file-name-directory
                                       buffer-file-name)))))
        (goto-char (+ start 2)))
      (org-draw))))

(defun org-new ()
  "Creates a new `org-mode' file stamped with the current date."
  (interactive)
  (let* ((current-time (format-time-string "%Y-%m-%d"))
         (org-file-name (read-from-minibuffer "Enter file name: "))
         (file-path (concat current-time "-" org-file-name ".org")))
    (cond
     ((file-exists-p file-path) (message "File already exists. Skipping"))
     (t (write-region "" nil file-path t)))))

(provide 'init-org)
;;; init-org.el ends here
