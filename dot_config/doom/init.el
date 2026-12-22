;;; $DOOMDIR/init.el -*- lexical-binding: t; -*-

(doom! :input
       :completion
       (corfu +orderless)  ; complete with cap(f), cape and a flying feather!
       vertico           ; the search engine of the future

       :ui

       doom                ; what makes DOOM look the way it does
       dashboard           ; a nifty splash screen for Emacs
       hl-todo           ; highlight TODO/FIXME/NOTE/DEPRECATED/HACK/REVIEW
       modeline          ; snazzy, Atom-inspired modeline, plus API
       ophints           ; highlight the region an operation acts on
       (popup +defaults)   ; tame sudden yet inevitable temporary windows
       (vc-gutter +pretty) ; vcs diff in the fringe
       vi-tilde-fringe   ; fringe tildes to mark beyond EOB
       window-select     ; visually switch windows
       smooth-scroll     ; So smooth you won't believe it's not butter
       tabs              ; a tab bar for Emacs

       :editor
       (evil +everywhere); come to the dark side, we have cookies
       file-templates    ; auto-snippets for empty files
       fold              ; (nigh) universal code folding
       (format +onsave)  ; automated prettiness
       snippets          ; my elves. They type so I don't have to
       (whitespace +guess +trim)  ; a butler for your whitespace
       word-wrap         ; soft wrapping with language-aware indent

       :emacs
       (dired +dirvish +icons) ; making dired pretty [functional]
       electric          ; smarter, keyword-based electric-indent
       tramp             ; remote files at your arthritic fingertips
       undo              ; persistent, smarter undo for your inevitable mistakes
       vc                ; version-control and Emacs, sitting in a tree

       :term
       eshell            ; the elisp shell that works everywhere

       :checkers
       syntax              ; tasing you for every semicolon you forget
       (spell +flyspell +hunspell +everywhere) ; tasing you for misspelling mispelling

       :tools
       debugger
       direnv
       (editorconfig)
       (eval +overlay)
       lookup
       (lsp +eglot)
       magit
       make
       tree-sitter

       :os
       (:if (featurep :system 'macos) macos)  ; improve compatibility with macOS

       :lang
       (cc +lsp +tree-sitter)
       (python +lsp +tree-sitter)
       (rust +lsp +tree-sitter)
       (zig +lsp +tree-sitter)

       emacs-lisp
       (json +tree-sitter)
       (yaml +tree-sitter)
       markdown
       org
       sh
       data

       :config
       (default +bindings))

;; If you're a dark-mode user who suffers from the "flash of white Emacs" when
;; you first open Emacs, uncomment this (and adjust the color as you like).
;; (add-to-list 'initial-frame-alist '(background-color . "#000000"))
