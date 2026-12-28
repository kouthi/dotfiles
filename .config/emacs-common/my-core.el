;;; my-core.el --- Core shared Emacs settings -*- lexical-binding: t; -*-

(setq-default fill-column 90)

(setq select-enable-clipboard nil
      calendar-week-start-day 1)

(when (eq system-type 'darwin)
  (setq mac-option-modifier 'none
        ns-option-modifier 'none
        mac-right-command-modifier 'meta
        ns-right-command-modifier 'meta))

;; Load optional machine-local overrides shared across all Emacs profiles.
(let ((local-file (expand-file-name
                   "emacs-common/local.el"
                   (or (getenv "XDG_CONFIG_HOME")
                       (expand-file-name "~/.config")))))
  (when (file-exists-p local-file)
    (load local-file 'noerror 'nomessage)))

(provide 'my-core)
;;; my-core.el ends here
