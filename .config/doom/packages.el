;; -*- no-byte-compile: t; -*-
;;; $DOOMDIR/packages.el

;; To install a package with Doom you must declare them here and run 'doom sync'
;; on the command line, then restart Emacs for the changes to take effect -- or
;; use 'M-x doom/reload'.

;; Disable `pangu-spacing' included by `:input japanese'
(package! pangu-spacing :disable t)

;; Disable `evil-snipe' included by `:editor evil' to restore Vim's `s' and `S'
(package! evil-snipe :disable t)

;; GitHub Copilot
(package! copilot
  :recipe (:host github :repo "copilot-emacs/copilot.el" :files ("*.el")))
