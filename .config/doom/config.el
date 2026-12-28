;;; $DOOMDIR/config.el -*- lexical-binding: t; -*-

;; Place your private configuration here! Remember, you do not need to run 'doom
;; sync' after modifying this file!

;;
;;; Shared Modules

(add-to-list 'load-path
             (expand-file-name "emacs-common"
                               (or (getenv "XDG_CONFIG_HOME")
                                   (expand-file-name "~/.config"))))

(mapc #'require
      '(my-core
        my-ui
        my-evil
        my-japanese
        my-spell
        my-org
        my-markdown
        my-copilot))

;;
;;; General & UI

(setq display-line-numbers-type nil
      which-key-idle-delay 0.4
      which-key-idle-secondary-delay 0.01
      doom-scratch-initial-major-mode 'text-mode
      initial-major-mode 'text-mode)

;; Disable `global-hl-line-mode' everywhere.
(setq global-hl-line-modes nil)

;; Show trailing whitespace in prog/text modes (Doom disables it in Org automatically).
(add-hook! '(prog-mode-hook text-mode-hook) #'doom-enable-show-trailing-whitespace-h)

;; Omit ASCII/image banner on Doom dashboard (cf. `dotspacemacs-startup-banner').
(remove-hook '+dashboard-functions #'+dashboard-widget-banner)

;;
;;; Fonts

(setq doom-font
      (font-spec :family my/font-family
                 :size my/font-size
                 :weight 'normal
                 :width 'normal)
      doom-variable-pitch-font (font-spec :family my/variable-pitch-font-family)
      doom-big-font (font-spec :family my/font-family :size my/big-font-size))

(add-hook! 'after-setting-font-hook #'my/setup-japanese-fonts)

;;
;;; Themes & macOS Appearance Sync

(setq doom-theme
      (if (featurep :system 'macos)
          '(leuven-dark . leuven)
        'leuven))

(custom-theme-set-faces! 'leuven
  '(fringe :background "white")
  '(org-drawer :height 0.2)
  '(org-special-keyword :height 0.8)
  '(org-property-value :height 0.8))

(custom-theme-set-faces! 'leuven-dark
  '(fringe :background "#25202a")
  '(org-drawer :height 0.2)
  '(org-special-keyword :height 0.8)
  '(org-property-value :height 0.8)
  ;; Unlike `leuven', `leuven-dark' lacks `doom-modeline' faces, leaving bright
  ;; text on its tan mode line.
  '((doom-modeline-info
     doom-modeline-warning
     doom-modeline-urgent
     doom-modeline-debug
     doom-modeline-buffer-modified
     doom-modeline-project-dir
     doom-modeline-evil-normal-state
     doom-modeline-evil-insert-state
     doom-modeline-evil-visual-state)
    :inherit mode-line-emphasis))

(when (and (featurep :system 'macos)
           (boundp 'ns-system-appearance))
  (defun my/sync-theme-to-macos-appearance (appearance)
    "Sync Doom's active theme to macOS system APPEARANCE (`light' or `dark')."
    (when-let* ((target-theme (pcase appearance
                                ('dark 'leuven-dark)
                                ('light 'leuven)))
                ((not (equal custom-enabled-themes (list target-theme)))))
      (mapc #'disable-theme custom-enabled-themes)
      (load-theme target-theme t)))

  (add-hook 'ns-system-appearance-change-functions
            #'my/sync-theme-to-macos-appearance))

;;
;;; Vertico

(after! vertico
  (defvar my/vertico-hide-dotfiles t
    "When non-nil, hide dotfiles in Vertico file completion unless input starts with `.'.")

  (defadvice! my/vertico--hide-dotfiles-a (cands)
    "Hide dotfiles in Vertico file completion unless input explicitly starts with `.'."
    :filter-return #'completion-pcm--filename-try-filter
    (if (and my/vertico-hide-dotfiles
             (bound-and-true-p vertico-mode)
             (minibufferp)
             (eq 'file (vertico--metadata-get 'category)))
        (let* ((content (minibuffer-contents-no-properties))
               (input (if (and (stringp vertico--base)
                               (not (string-empty-p vertico--base))
                               (string-prefix-p vertico--base content))
                          (substring content (length vertico--base))
                        (file-name-nondirectory content))))
          (if (string-match-p "\\(?:\\`\\|[[:space:]]\\)\\(?:[=^`~%]\\|\\\\\\)?\\." input)
              cands
            (cl-remove-if
             (lambda (cand)
               (and (string-prefix-p "." cand)
                    (not (string-prefix-p "./" cand))
                    (not (string-prefix-p "../" cand))))
             cands)))
      cands)))

;;
;;; Migemo, Orderless & Search

(after! orderless
  (defun my/orderless-migemo (component)
    "Match ASCII COMPONENT as a Migemo regexp when cmigemo is active."
    (when (and (featurep 'migemo)
               (bound-and-true-p migemo-process)
               (process-live-p migemo-process)
               (>= (length component) 2)
               (string-match-p "\\`[a-zA-Z0-9_-]+\\'" component))
      (let ((pattern (migemo-get-pattern component)))
        (condition-case nil
            (progn (string-match-p pattern "") pattern)
          (invalid-regexp nil)))))

  ;; Fast non-Migemo style for English-only categories (M-x, describe-*, etc.)
  (orderless-define-completion-style my/orderless-fast
    "Orderless without Migemo for English-only completion categories."
    (orderless-matching-styles '(orderless-literal orderless-regexp)))

  (add-to-list 'orderless-matching-styles #'my/orderless-migemo 'append)

  (dolist (cat '(command function variable symbol face))
    (setf (alist-get cat completion-category-overrides)
          '((styles my/orderless-fast basic)))))

(when (featurep :system 'macos)
  (after! consult
    ;; macOS BSD `locate' rejects GNU long options (e.g. `--ignore-case');
    ;; use Spotlight (`mdfind') instead.
    (setq consult-locate-args "mdfind -name"))

  (defconst my/mdfind-content-script
    "opts=(); terms=(); bs='\\'; dq='\"'
while (( $# )); do
  if [[ $1 == -onlyin && $# -ge 2 ]]; then
    d=$2; [[ $d == \\~ ]] && d=$HOME || d=${d/#\\~\\//$HOME/}
    opts+=(-onlyin \"$d\")
    shift 2
  else
    t=${${1//\"$bs\"/$bs$bs}//\"$dq\"/$bs$dq}
    terms+=(\"kMDItemTextContent == ${dq}*${t}*${dq}c\")
    shift
  fi
done
(( $#terms )) || exit 0
exec mdfind \"${opts[@]}\" \"${(j: && :)terms}\""
    "Zsh helper that turns terms into strict `mdfind' `kMDItemTextContent' AND queries.")

  (defun my/search-mdfind ()
    "Search file contents strictly via macOS Spotlight (`mdfind')."
    (interactive)
    (require 'consult)
    ;; Pass the script as a symbol so `consult--build-args' evaluates it
    ;; without splitting on whitespace.
    (dlet ((consult-locate-args (list "/bin/zsh" "-fc" 'my/mdfind-content-script "_")))
      (consult-locate)))

  (map! :leader
        (:prefix "f"
         :desc "Spotlight search (mdfind)" "m" #'my/search-mdfind)))

;;
;;; Org

(setq +org-capture-notes-file "capture.org")

(after! org
  (setq org-fontify-whole-heading-line nil
        org-hide-emphasis-markers nil
        org-startup-folded 'showeverything))

(after! org-modern
  (setq org-modern-timestamp nil
        org-modern-keyword nil
        org-modern-list '((?* . "⁇") (?+ . "‼") (?- . "‣"))))

;;
;;; Copilot

(use-package! copilot
  :defer t
  :init
  (setq copilot-install-dir (doom-profile-cache-dir t "copilot")))

;;
;;; Machine-local Overrides

(load! "local" nil t)
