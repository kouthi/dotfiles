;;; my-copilot.el --- Shared GitHub Copilot settings -*- lexical-binding: t; -*-

(defvar copilot-completion-map)
(defvar copilot-disable-predicates)
(defvar copilot-disable-display-predicates)

(defun my/copilot-disable-during-ddskk ()
  "Return non-nil when DDSKK is actively converting."
  (and (boundp 'skk-henkan-mode)
       (memq skk-henkan-mode '(on active))))

(defun my/maybe-enable-copilot-h ()
  "Enable `copilot-mode' when installed."
  (when (fboundp 'copilot-mode)
    (copilot-mode 1)))

(add-hook 'prog-mode-hook #'my/maybe-enable-copilot-h)

(with-eval-after-load 'copilot
  (define-key copilot-completion-map (kbd "<tab>") #'copilot-accept-completion)
  (define-key copilot-completion-map (kbd "TAB") #'copilot-accept-completion)
  (define-key copilot-completion-map (kbd "C-<tab>") #'copilot-accept-completion-by-word)
  (define-key copilot-completion-map (kbd "C-TAB") #'copilot-accept-completion-by-word)
  (define-key copilot-completion-map (kbd "M-n") #'copilot-next-completion)
  (define-key copilot-completion-map (kbd "M-p") #'copilot-previous-completion)
  (add-to-list 'copilot-disable-predicates #'my/copilot-disable-during-ddskk)
  (add-to-list 'copilot-disable-display-predicates #'my/copilot-disable-during-ddskk))

(provide 'my-copilot)
;;; my-copilot.el ends here
