;;; init-startup.el --- Lightweight custom GNU Emacs startup page -*- lexical-binding: t -*-

;;; Commentary:
;; Zero-dependency startup screen with GNU Emacs ASCII art and quick actions.
;; Renders only when Emacs starts without file arguments, adding negligible
;; overhead to startup time.

;;; Code:

(defconst startup-buffer-name "*GNU Emacs*"
  "Name of the custom startup buffer.")

(defconst startup-ascii-logo
  '("   ____ _   _ _   _   _____ __  __    _    ____ ____  "
    "  / ___| \\ | | | | | | ____|  \\/  |  / \\  / ___/ ___| "
    " | |  _|  \\| | | | | |  _| | |\\/| | / _ \\| |   \\___ \\ "
    " | |_| | |\\  | |_| | | |___| |  | |/ ___ \\ |___ ___) |"
    "  \\____|_| \\_|\\___/  |_____|_|  |_/_/   \\_\\____|____/ ")
  "ASCII art banner for the custom GNU Emacs startup page.")

(defconst startup-quotes
  '("The extensible, customizable, self-documenting real-time display editor."
    "M-x butterfly — real programmers use butterflies."
    "Show me the code, and I will eval it."
    "C-h f and C-h v are your best friends.")
  "Short quotes displayed at the bottom of the startup buffer.")

(defun startup-open-config ()
  "Open `user-emacs-directory' in Dired."
  (interactive)
  (find-file user-emacs-directory))

(defun startup-switch-buffer ()
  "Switch buffer using `consult-buffer' when available."
  (interactive)
  (if (fboundp 'consult-buffer)
      (call-interactively #'consult-buffer)
    (call-interactively #'switch-to-buffer)))

(defun startup-open-scratch ()
  "Switch to the `*scratch*' buffer."
  (interactive)
  (switch-to-buffer (get-buffer-create "*scratch*")))

(defvar-keymap startup-mode-map
  :doc "Keymap for `startup-mode'."
  :parent special-mode-map
  "f" #'find-file
  "b" #'startup-switch-buffer
  "p" #'startup-open-config
  "s" #'startup-open-scratch
  "g" #'startup-refresh
  "q" #'quit-window)

(define-derived-mode startup-mode special-mode "GNU Emacs"
  "Major mode for the custom GNU Emacs startup screen."
  (setq-local truncate-lines t
              cursor-type nil
              global-hl-line-mode nil
              mode-line-format nil))

(with-eval-after-load 'evil
  (evil-set-initial-state 'startup-mode 'motion)
  (evil-define-key* 'motion startup-mode-map
    (kbd "f") #'find-file
    (kbd "b") #'startup-switch-buffer
    (kbd "p") #'startup-open-config
    (kbd "s") #'startup-open-scratch
    (kbd "g") #'startup-refresh
    (kbd "q") #'quit-window))

(defun startup--center-padding (text width)
  "Return leading spaces to center TEXT within WIDTH columns."
  (make-string (max 0 (/ (- width (length text)) 2)) ?\s))

(defun startup--insert-centered (text width &optional face)
  "Insert TEXT centered within WIDTH columns, optionally with FACE."
  (insert (startup--center-padding text width))
  (if face
      (insert (propertize text 'face face))
    (insert text))
  (insert "\n"))

(defun startup--insert-action (key label hint fn width)
  "Insert a centered clickable action line for KEY, LABEL, HINT, and FN."
  (let* ((left (format "[%s] %s" key label))
         (line (format "%-22s %-7s" left hint))
         (pad (startup--center-padding line width)))
    (insert pad)
    (insert-text-button
     left
     'action (lambda (_) (call-interactively fn))
     'follow-link t
     'face 'font-lock-keyword-face
     'help-echo label)
    (insert (make-string (max 1 (- 23 (length left))) ?\s))
    (insert (propertize hint 'face 'shadow))
    (insert "\n")))

(defun startup-render ()
  "Render the custom GNU Emacs startup buffer."
  (let* ((buf (get-buffer-create startup-buffer-name))
         (win (get-buffer-window buf))
         (width (if win (window-body-width win) (frame-width)))
         (height (if win (window-body-height win) (frame-height)))
         (top-pad (max 2 (/ (- height 18) 3)))
         (quote-str (nth (random (length startup-quotes)) startup-quotes))
         (stats (format "GNU Emacs %s  •  Loaded in %s (%d GCs)"
                        emacs-version (emacs-init-time "%.3f s") gcs-done)))
    (with-current-buffer buf
      (let ((inhibit-read-only t))
        (erase-buffer)
        (insert (make-string top-pad ?\n))
        (dolist (line startup-ascii-logo)
          (startup--insert-centered line width 'font-lock-constant-face))
        (insert "\n")
        (startup--insert-centered stats width 'font-lock-comment-face)
        (insert "\n\n")
        (startup--insert-action "f" "Find file"      "SPC f f"   #'find-file width)
        (startup--insert-action "b" "Switch buffer"  "SPC b b"   #'startup-switch-buffer width)
        (startup--insert-action "p" "Open config"    "SPC f p"   #'startup-open-config width)
        (startup--insert-action "s" "Scratch buffer" "SPC x"     #'startup-open-scratch width)
        (startup--insert-action "q" "Close"          "q"         #'quit-window width)
        (insert "\n\n")
        (startup--insert-centered quote-str width 'font-lock-string-face))
      (startup-mode)
      (goto-char (point-min)))
    buf))

(defun startup-refresh ()
  "Re-render the startup buffer to match the current window size."
  (interactive)
  (startup-render))

(defun startup-show ()
  "Display the custom startup page if Emacs started without a file buffer."
  (when (and (not noninteractive)
             (string= (buffer-name) "*scratch*")
             (not buffer-file-name))
    (switch-to-buffer (startup-render))))

(add-hook 'emacs-startup-hook #'startup-show)

(provide 'init-startup)
;;; init-startup.el ends here
