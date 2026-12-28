;;; my-evil.el --- Shared Evil settings -*- lexical-binding: t; -*-

(defvar evil-insert-state-cursor)
(defvar evil-normal-state-map)

(with-eval-after-load 'evil
  (setq evil-insert-state-cursor '("chartreuse1" box))
  (define-key evil-normal-state-map (kbd "C-a") #'evil-numbers/inc-at-pt)
  (define-key evil-normal-state-map (kbd "C-x") #'evil-numbers/dec-at-pt))

(provide 'my-evil)
;;; my-evil.el ends here
