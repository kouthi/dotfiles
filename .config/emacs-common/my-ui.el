;;; my-ui.el --- Shared UI, font, and geometry settings -*- lexical-binding: t; -*-

(require 'my-core)

(defvar my/font-family "HackGen Console NF"
  "Primary monospace font family.")

(defvar my/variable-pitch-font-family "HackGen35 Console NF"
  "Primary variable-pitch font family.")

(defvar my/font-size 16
  "Default font pixel size (override in emacs-common/local.el).")

(defvar my/big-font-size 21
  "Enlarged font pixel size for presentation/big-font mode.")

;; WSL default frame geometry
(when (and (eq system-type 'gnu/linux) (getenv "WSLENV"))
  (add-to-list 'default-frame-alist '(width . 95))
  (add-to-list 'default-frame-alist '(height . 56)))

;; Must be set before `leuven-theme' and `leuven-dark-theme' are loaded.
(setq leuven-scale-outline-headlines nil
      leuven-scale-org-agenda-structure nil
      leuven-dark-scale-outline-headlines nil
      leuven-dark-scale-org-agenda-structure nil)

(defun my/setup-japanese-fonts (&rest _)
  "Configure Japanese JIS X 0208 and ideographic space fallback fonts."
  (when (and (display-graphic-p) (fboundp 'set-fontset-font))
    (when (find-font (font-spec :family "Migu 1M"))
      (set-fontset-font t 'japanese-jisx0208 (font-spec :family "Migu 1M")))
    (when (find-font (font-spec :family my/font-family))
      (set-fontset-font t '(#x3000 . #x3000) (font-spec :family my/font-family)))))

(provide 'my-ui)
;;; my-ui.el ends here
