;;; -*- lexical-binding: t -*-

;; deal with msys2 environment windows paths
(setq package-gnupghome-dir "/c/Users/User/.emacs.d/elpa/gnupg")
(setenv "GNUPGHOME" "/c/Users/User/.gnupg")

(global-unset-key (kbd "C-z"))

;; UTF-8 as default encoding
(set-language-environment 'utf-8)
(set-default-coding-systems 'utf-8-unix)
(set-keyboard-coding-system 'utf-8-unix)

;; add this especially on Windows, else python output problem
(set-terminal-coding-system 'utf-8-unix)

;; to fix HELLO file slow-down: set all fontsets to consolas
(set-fontset-font "fontset-default" '(#x00000 . #xfffff) "Consolas")
;; then set han to yahei and emoji
(set-fontset-font "fontset-default" 'han "Microsoft Yahei UI")
(set-fontset-font "fontset-default" 'emoji "Segoe UI Emoji")

(use-package emacs
  :bind
  (("C-c i c" . (lambda () (interactive) (set-input-method "pyim")))
   ("C-c i g" . (lambda () (interactive) (set-input-method "german")))
   ("C-c i t" . (lambda () (interactive) (set-input-method "TeX")))
   ("M-o" . other-window))

  :custom
  ;; for syncing org agenda after git pull
  (global-auto-revert-mode t)
  (auto-fill-function 'do-auto-fill t)
  (calendar-week-start-day 1)
  (completion-ignore-case t)
  (default-input-method "german")
  (display-battery-mode t)
  (display-time-mode t)
  (electric-pair-mode t)
  (enable-local-variables :safe)
  (indent-tabs-mode nil)
  (inhibit-startup-screen t)
  (menu-bar-mode t)
  (network-security-level 'paranoid)
  (ring-bell-function 'ignore)
  (read-buffer-completion-ignore-case t)
  (read-file-name-completion-ignore-case t)
  (treesit-language-source-alist
   '((sml "https://github.com/MatthewFluet/tree-sitter-sml" "v0.22.0" nil nil "cpp")
     (typst "https://github.com/Ziqi-Yang/tree-sitter-typst" nil nil nil "cpp")
     (nix "https://github.com/nix-community/tree-sitter-nix" "v0.3.0" nil nil "cpp")
))
  (require-final-newline t)
  (scroll-bar-mode t)
  (tab-always-indent 'complete)
  (tool-bar-mode nil))

(use-package pyim
  :ensure t)

(use-package pyim-basedict
  :ensure t
  :config
  (pyim-basedict-enable))

(use-package shr
  :custom
  (shr-cookie-policy nil)
  (shr-inhibit-images t)
  (shr-use-colors nil))

(use-package vertico
  :ensure t
  :custom
  (vertico-mode t))


(add-to-list 'package-archives '("melpa" . "https://melpa.org/packages/") t)

(use-package nix-ts-mode
  :mode ("\\.nix\\'")
  :ensure t)

(use-package sml-ts-mode
  :mode ("\\.sml\\'")
  :ensure t)

;; for gopass passwords
(use-package clean-mode
  :mode ("\\.com\\'"))

(use-package ledger-mode
  :ensure t
  :mode ("\\.ledger\\'"))

(use-package org
  :config
  (set-face-attribute 'org-block nil :inherit 'fixed-pitch)
  :bind
  (("C-c a" . org-agenda))
  :custom
  (org-agenda-custom-commands '(("o" "Overdue TODOs" tags-todo "+TIMESTAMP<\"<today>\"")))
  (org-agenda-inhibit-startup t)
  (org-agenda-window-setup 'current-window)
  (org-agenda-start-with-log-mode nil)
  (org-clock-mode-line-total 'current)
  (org-agenda-prefix-format
   '((agenda . " %i %?-12t% s")
     (todo . " %i %-12:c")
     (tags . " %i %-12:c")
     (search . " %i %-12:c")))
  (org-directory "/Users/User/Projects/agenda/")
  ;; Use full agenda file path to speed up loading
  (org-agenda-files
   (mapcar #'(lambda (s) (concat "/Users/User/Projects/agenda/" s))
   '("future.org" "one-off.org" "repeat.org" "uni.org")))
  (org-agenda-span 'day)
  (org-display-custom-times nil)
  (org-time-stamp-custom-formats '("%m-%d" . "%H:%M")))

(use-package ispell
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
  (user-mail-address "gyuchen86@gmail.com")

  ;; Reading mail: Gmail IMAP
  (gnus-select-method
   '(nnimap "gmail"
             (nnimap-address "imap.gmail.com")
             (nnimap-server-port 993)
             (nnimap-stream ssl)))

  ;; show already read msgs
  (gnus-parameters nil
   '(("^nnimap\\+gmail:INBOX$" (display . all))))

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
   '(ledger-mode nix-ts-mode pyim pyim-basedict sml-ts-mode typst-ts-mode
                 vertico))
 '(woman-manpath
   '("/usr/man" "/usr/share/man" "/usr/local/man"
     "c:/msys64/ucrt64/share/man")))
