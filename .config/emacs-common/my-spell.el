;;; my-spell.el --- Shared ispell and flyspell settings -*- lexical-binding: t; -*-

(defvar ispell-local-dictionary-alist)
(defvar flyspell-generic-check-word-predicate)

(with-eval-after-load 'ispell
  (setq ispell-local-dictionary-alist
        '((nil "[a-zA-Z]" "[^a-zA-Z]" "'" t ("-d" "en" "--encoding=utf-8") nil utf-8))))

(with-eval-after-load 'flyspell
  (defvar-local my/flyspell--orig-predicate nil)

  (defun my/flyspell-check-word-p ()
    "Skip words shorter than 3 chars while preserving mode-specific predicate."
    (and (or (null my/flyspell--orig-predicate)
             (funcall my/flyspell--orig-predicate))
         (let ((word (thing-at-point 'word t)))
           (and word (>= (length word) 3)))))

  (defun my/flyspell-setup-predicate-h ()
    "Wrap existing `flyspell-generic-check-word-predicate' with length check."
    (unless (eq flyspell-generic-check-word-predicate #'my/flyspell-check-word-p)
      (setq-local my/flyspell--orig-predicate flyspell-generic-check-word-predicate
                  flyspell-generic-check-word-predicate #'my/flyspell-check-word-p)))

  (add-hook 'flyspell-mode-hook #'my/flyspell-setup-predicate-h 90))

(provide 'my-spell)
;;; my-spell.el ends here
