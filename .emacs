;;; -*- lexical-binding: t -*-

;; deal with msys2 environment windows paths
;; explicitly set gnupghome to be compatible with windows
(setq package-gnupghome-dir "~/.emacs.d/elpa/gnupg")
(setenv "GNUPGHOME" "~/.gnupg")

;; I often inadvertently press C-z and freeze emacs
(global-unset-key (kbd "C-z"))

;; UTF-8 as default encoding, and use unix style endings
(set-language-environment 'utf-8)
(set-default-coding-systems 'utf-8-unix)
(set-keyboard-coding-system 'utf-8-unix)

;; to fix HELLO file slow-down: disable font lookup and set all
;; fontsets to consolas
(set-fontset-font "fontset-default" '(#x00000 . #xfffff) "Consolas")

;; I need han script, set han script to yahei and emoji
(set-fontset-font "fontset-default" 'han "Microsoft Yahei UI")
(set-fontset-font "fontset-default" 'emoji "Segoe UI Emoji")

(use-package emacs
  :bind
  ;; keyboard shortcuts for input methods needs to be (interactive),
  ;; so I wrote some lambda functions for them.
  (("C-c i c" . (lambda () (interactive) (set-input-method "pyim")))
   ("C-c i g" . (lambda () (interactive) (set-input-method "german-prefix")))
   ("C-c i t" . (lambda () (interactive) (set-input-method "TeX")))
   ("M-o" . other-window))

  :custom
  ;; don't ask, just revert the buffer to the latest version whenever
  ;; a file is changed
  (global-auto-revert-mode t)
  ;; use auto-fill everywhere, to keep line-width under control
  (auto-fill-function 'do-auto-fill t)
  ;; week starts on monday for me
  (calendar-week-start-day 1)
  ;; do not be case sensitive when using completion feature
  (completion-ignore-case t)
  ;; i mainly type german, if not typing english
  (default-input-method "german")
  ;; i hide task bar to maximize screen real estate, but battery
  ;; status is important
  (display-battery-mode t)
  ;; same goes for current time
  (display-time-mode t)
  ;; make all parens auto complete
  (electric-pair-mode t)
  ;; use spaces instead of tabs for indentation, more consistency
  (indent-tabs-mode nil)
  ;; do not show a useless startup screen with the gnu logo on it
  (inhibit-startup-screen t)
  ;; make features and functions discoverable
  (menu-bar-mode t)
  ;; ignore ringing bell in terminal
  (ring-bell-function 'ignore)
  ;; be case insensitive for buffer completion
  (read-buffer-completion-ignore-case t)
  ;; same for file name completion
  (read-file-name-completion-ignore-case t)
  ;; treesit languages that i use
  (treesit-language-source-alist
   '((nix "https://github.com/nix-community/tree-sitter-nix" "v0.3.0" nil nil "cpp")))
  ;; always end files on a new line character
  (require-final-newline t)
  ;; always show scroll bar, visually indicate position in a buffer
  (scroll-bar-mode t)
  ;; pressing tab:  first try indent, then auto-complete
  (tab-always-indent 'complete)
  ;; treat all use-package invocation as requiring installation,
  ;; unless :ensure nil is set
  (use-package-always-ensure t)
  ;; view man pages on windows
  (woman-manpath
   '("/usr/man" "/usr/share/man" "/usr/local/man"
     "c:/msys64/ucrt64/share/man"))
  ;; disable tool bar with huge icons
  (tool-bar-mode nil))

(use-package pyim)

(use-package pyim-basedict
  :config
  (pyim-basedict-enable))

(use-package shr
  :ensure nil
  :custom
  (shr-cookie-policy nil)
  (shr-inhibit-images t)
  (shr-use-colors nil))

(use-package vertico
  :custom
  (vertico-mode t))

(use-package sml-mode
  :mode ("\\.sml\\'")
  :custom
  (sml-program-name "poly"))

(add-to-list 'package-archives '("melpa" . "https://melpa.org/packages/") t)

(use-package nix-ts-mode
  :mode ("\\.nix\\'"))

;; for gopass passwords
(use-package clean-mode
  :ensure nil
  :mode ("\\.com\\'"))

(use-package ledger-mode
  :mode ("\\.ledger\\'"))

(use-package org
  :ensure nil
  :hook
  (org-mode . endless/org-ispell)
  :config
  (defun endless/org-ispell ()
    "Configure `ispell-skip-region-alist' for `org-mode'."
    (make-local-variable 'ispell-skip-region-alist)
    (add-to-list 'ispell-skip-region-alist '(org-property-drawer-re))
    (add-to-list 'ispell-skip-region-alist '("^#\\+.*$"))
    ;; begin export must be after the broader #+.* skip region
    (add-to-list 'ispell-skip-region-alist '("^#\\+BEGIN_SRC" . "^#\\+END_SRC"))
    (add-to-list 'ispell-skip-region-alist '("^#\\+BEGIN_EXPORT" . "^#\\+END_EXPORT")))
  :bind
  (("C-c a" . org-agenda))
  :custom
  (org-agenda-custom-commands '(("o" "Overdue TODOs" tags-todo "+TIMESTAMP<\"<today>\"")))
  (org-agenda-inhibit-startup t)
  (org-agenda-span 'day)
  (org-agenda-start-with-log-mode nil)
  (org-agenda-window-setup 'current-window)
  (org-latex-compiler "lualatex")
  (org-clock-mode-line-total 'current)
  (org-directory "~/Projects/agenda/")
  (org-display-custom-times nil)
  (org-time-stamp-custom-formats '("%m-%d" . "%H:%M"))
  (org-agenda-prefix-format
   '((agenda . " %i %?-12t% s")
     (todo . " %i %-12:c")))
  ;; Use full agenda file path to speed up loading on windows
  (org-agenda-files
   '("~/Projects/agenda/future.org"
     "~/Projects/agenda/one-off.org"
     "~/Projects/agenda/repeat.org"
     "~/Projects/agenda/uni.org")))

(use-package ispell
  :ensure nil
  :custom
  (ispell-program-name "hunspell")
  (ispell-dictionary "de_DE,en_US")
  ;; For saving words to the personal dictionary, don't infer it from
  ;; the locale, otherwise it would save to ~/.hunspell_de_DE.
  (ispell-personal-dictionary "~/.config/hunspell_personal_dictionary")
  :config
  ;; ispell-set-spellchecker-params has to be called
  ;; before ispell-hunspell-add-multi-dic will work
  (ispell-set-spellchecker-params)
  (ispell-hunspell-add-multi-dic "de_DE,en_US")
  ;; The personal dictionary file has to exist, otherwise hunspell will
  ;; silently not use it.
  (unless (file-exists-p ispell-personal-dictionary)
    (write-region "" nil ispell-personal-dictionary nil 0)))

(use-package dired
  :ensure nil
  :bind (:map dired-mode-map ("\\" . yc/dired-open-files))
  :config
  (defun yc/dired-open-single-file (s)
    ; use '(16) to force org-open-file to use system program
    (org-open-file s '(16)))
  (defun yc/dired-open-files ()
    (interactive)
    (mapcar #'yc/dired-open-single-file (dired-get-marked-files))))

(use-package gnus
  :ensure nil  ; built into Emacs
  :custom
  (user-full-name "Yuchen Guo")
  (user-mail-address "guo@apvc.uk")

  ;; Reading mail: Gmail IMAP
  (gnus-select-method
   '(nnimap "gmail"
             (nnimap-user "gyuchen86@gmail.com")
             (nnimap-address "imap.gmail.com")
             (nnimap-server-port 993)
             (nnimap-stream ssl)))

  ;; Offline mode via the Gnus Agent
  ; enable the agent (nnimap is agentized automatically)
  (gnus-agent t)
  ; don't go online automatically
  (gnus-agent-go-online nil)
  ; push read/unread marks to the server when plugging in
  (gnus-agent-synchronize-flags t)
  ; queue outgoing mail while unplugged
  (gnus-agent-queue-mail t)

  ;; Sending mail: msmtp
  (message-send-mail-function 'message-send-mail-with-sendmail)
  (sendmail-program "msmtp")
  (message-sendmail-extra-arguments '("--read-envelope-from"))
  (message-sendmail-f-is-evil t)
  (mail-specify-envelope-from t)
  (mail-envelope-from 'header)

  ;; skip the lengthy wait
  (nnmail-expiry-wait 'never)

  ;; Gmail keeps sent mail itself, so don't store a duplicate
  (gnus-message-archive-group nil)

  ;; some common path settings
  (gnus-server-alist
   '(("archive" nnfolder "archive"
      (nnfolder-directory "~/Mail/archive")
      (nnfolder-active-file "~/Mail/archive/active")
      (nnfolder-get-new-mail nil)
      (nnfolder-inhibit-expiry t)))))

(custom-set-faces
 ;; custom-set-faces was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 '(default ((t (:family "Consolas"))))
 '(org-block ((t (:family "Consolas")))))

(custom-set-variables
 ;; custom-set-variables was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 '(package-selected-packages
   '(ledger-mode nix-ts-mode pyim pyim-basedict vertico)))
