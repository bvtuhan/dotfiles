;;; $DOOMDIR/packages.el -*- lexical-binding: t; no-byte-compile: t -*-

(package! yellowbeans-theme
  :recipe (:host github
           :repo "bvtuhan/yellowbeans-theme-emacs"))

(package! copilot
  :recipe (:host github
           :repo "copilot-emacs/copilot.el"
           :files ("*.el")))

(package! dired-sidebar)
