;;; my-org.el --- Shared Org settings -*- lexical-binding: t; -*-

(require 'cl-lib)

(defvar org-directory)
(defvar org-default-notes-file)
(defvar org-agenda-files)
(defvar org-safe-remote-resources)
(defvar org-indent-indentation-per-level)
(defvar org-list-indent-offset)
(defvar org-agenda-include-diary)
(defvar org-export-with-drawers)
(defvar org-capture-templates)

;; Must be set before `org' loads.
(setq org-directory "~/onedrive"
      org-default-notes-file (expand-file-name "capture.org" org-directory)
      org-agenda-files (list org-directory)
      org-safe-remote-resources
      '("\\`https://fniessen\\.github\\.io/org-html-themes/org/setup/html-theme-bigblow\\.setup\\'"
        "\\`https://fniessen\\.github\\.io/org-html-themes/org/setup/html-theme-readtheorg\\.setup\\'"))

(defconst my/org-drawer-line-re
  "^[ \t]*:[[:alnum:]_@#%+-]+:.*\\(\n\\)"
  "Matches drawer/property lines such as :PROPERTIES:, :DATE: ..., :END:.")

(defun my/org-mode-setup-h ()
  "Buffer-local customizations for `org-mode'."
  (setq-local evil-auto-indent nil)
  (make-local-variable 'font-lock-extra-managed-props)
  (cl-pushnew 'line-height font-lock-extra-managed-props))

(add-hook 'org-mode-hook #'my/org-mode-setup-h)

(with-eval-after-load 'org
  (setq org-default-notes-file (expand-file-name "capture.org" org-directory)
        org-indent-indentation-per-level 0
        org-list-indent-offset 0
        org-agenda-include-diary t
        org-export-with-drawers '(not "LOGBOOK" "REVIEW_DATA")
        org-capture-templates
        (mapcar (lambda (template)
                  (list (car template) (cadr template) 'entry
                        (list 'file+headline "" (caddr template))
                        "* %T %?" :prepend t :empty-lines 1 :kill-buffer t))
                '(("j" "Note: note-takings to facilitate knowledge build-up process" "Note")
                  ("k" "Tips: how-to techniques, don't wanna forget, seriously" "Tips")
                  ("l" "Idea: fleeting thoughts, let's make them happen someday" "Idea"))))
  ;; Exclude drawer trailing newlines from line-height calculation
  (font-lock-add-keywords
   'org-mode
   `((,my/org-drawer-line-re 1 '(face nil line-height t) t))
   'append))

(provide 'my-org)
;;; my-org.el ends here
