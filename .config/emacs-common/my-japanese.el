;;; my-japanese.el --- Shared DDSKK and Japanese input settings -*- lexical-binding: t; -*-

(defvar skk-j-mode-function-key-usage)
(defvar skk-mode)
(defvar skk-mode-invoked)
(defvar skk-show-mode-show)
(defvar skk-show-mode-inline-overlays)
(defvar evil-org-mode-map)

(declare-function skk-mode "skk")
(declare-function skk-mode-invoke "skk")
(declare-function skk-require-module "skk")
(declare-function skk-latin-mode-on "skk")

(setq default-input-method "japanese-skk"
      skk-j-mode-function-key-usage 'conversion)

(with-eval-after-load 'skk-show-mode
  (defun my/skk-show-mode-inline-use-display-a (&rest _)
    "Use overlay `display' instead of `invisible'+`after-string' on non-empty spans.
Prevents Emacs from rendering `after-string' twice around text with `display'
properties (such as `org-modern' heading bullets: `SKK▼SKK')."
    (when-let* ((ol (car skk-show-mode-inline-overlays))
                ((overlayp ol))
                ((overlay-get ol 'invisible))
                ((< (overlay-start ol) (overlay-end ol)))
                (str (overlay-get ol 'after-string)))
      (overlay-put ol 'invisible nil)
      (overlay-put ol 'after-string nil)
      (overlay-put ol 'display str)))

  (defun my/skk-show-mode-inline-cleanup-a (fn &rest args)
    "Ensure inline mode indicator overlays are always cleaned up on quit."
    (unwind-protect
        (apply fn args)
      (when (bound-and-true-p skk-show-mode-inline-overlays)
        (mapc #'delete-overlay skk-show-mode-inline-overlays)
        (setq skk-show-mode-inline-overlays nil))))

  (advice-add 'skk-show-mode-inline-1 :after #'my/skk-show-mode-inline-use-display-a)
  (advice-add 'skk-show-mode-inline :around #'my/skk-show-mode-inline-cleanup-a))

(with-eval-after-load 'evil-org
  ;; Prevent insert-state `C-j' (`org-down-element') in `evil-org-mode-map'
  ;; from shadowing DDSKK's `C-j' (`skk-kakutei' / `skk-insert').
  (when (fboundp 'evil-define-key*)
    (evil-define-key* 'insert evil-org-mode-map (kbd "C-j") nil)))

(defun my/skk-enter-insert-state-h ()
  "Enable SKK in latin mode when entering Evil insert state."
  (when (require 'skk nil t)
    (unless (bound-and-true-p skk-mode-invoked)
      (skk-mode-invoke)
      (skk-require-module))
    (let ((skk-show-mode-show nil))
      (skk-mode 1)
      (skk-latin-mode-on))))

(defun my/skk-exit-insert-state-h ()
  "Disable SKK when exiting Evil insert state."
  (when (bound-and-true-p skk-mode)
    (skk-mode -1)))

(add-hook 'evil-insert-state-entry-hook #'my/skk-enter-insert-state-h)
(add-hook 'evil-insert-state-exit-hook #'my/skk-exit-insert-state-h)

(provide 'my-japanese)
;;; my-japanese.el ends here
