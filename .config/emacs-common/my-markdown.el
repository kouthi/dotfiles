;;; my-markdown.el --- Shared Markdown settings -*- lexical-binding: t; -*-

(defvar markdown-enable-math)
(defvar markdown-indent-on-enter)

(with-eval-after-load 'markdown-mode
  (setq markdown-enable-math t
        markdown-indent-on-enter nil))

(provide 'my-markdown)
;;; my-markdown.el ends here
