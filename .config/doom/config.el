;;; $DOOMDIR/config.el -*- lexical-binding: t; -*-

;; Place your private configuration here! Remember, you do not need to run 'doom
;; sync' after modifying this file!

;;
;;; General & UI

(setq-default fill-column 90)

(setq select-enable-clipboard nil
      calendar-week-start-day 1
      display-line-numbers-type nil
      which-key-idle-delay 0.4
      which-key-idle-secondary-delay 0.01
      doom-scratch-initial-major-mode 'text-mode
      initial-major-mode 'text-mode)

;; Doom enables `global-hl-line-mode' lazily on `doom-first-buffer-hook'.
(remove-hook 'doom-first-buffer-hook #'global-hl-line-mode)

;; Show trailing whitespace in prog/text modes (Doom disables it in Org automatically).
(add-hook! '(prog-mode-hook text-mode-hook) #'doom-enable-show-trailing-whitespace-h)

;; Highlight delimiters in programming modes (cf. `dotspacemacs-highlight-delimiters').
(add-hook 'prog-mode-hook #'rainbow-delimiters-mode)

;; Omit ASCII/image banner on Doom dashboard (cf. `dotspacemacs-startup-banner').
(remove-hook '+doom-dashboard-functions #'doom-dashboard-widget-banner)

;; WSL default frame geometry
(when (and (featurep :system 'linux) (getenv "WSLENV"))
  (add-to-list 'default-frame-alist '(width . 95))
  (add-to-list 'default-frame-alist '(height . 56)))

;;
;;; Fonts

(setq doom-font
      (font-spec :family "HackGen Console NF"
                 :size (if (and (featurep :system 'linux)
                                (string-match-p "L" (system-name)))
                           18
                         16)
                 :weight 'normal
                 :width 'normal)
      doom-variable-pitch-font (font-spec :family "HackGen35 Console NF")
      doom-big-font (font-spec :family "HackGen Console NF" :size 21))

(add-hook! 'after-setting-font-hook
  (defun my/setup-japanese-fonts-h ()
    "Configure Japanese JIS X 0208 and ideographic space fallback fonts."
    (when (find-font (font-spec :family "Migu 1M"))
      (set-fontset-font t 'japanese-jisx0208 (font-spec :family "Migu 1M")))
    (when (find-font (font-spec :family "HackGen Console NF"))
      (set-fontset-font t '(#x3000 . #x3000) (font-spec :family "HackGen Console NF")))))

;;
;;; Themes & macOS Appearance Sync

;; Must be set before `leuven-theme' is loaded.
(setq leuven-scale-outline-headlines nil
      leuven-scale-org-agenda-structure nil)

(defun my/macos-appearance->theme (appearance)
  "Return the Doom theme symbol corresponding to macOS APPEARANCE."
  (pcase appearance
    ('dark 'doom-dracula)
    ('light 'leuven)))

(setq doom-theme
      (if (featurep :system 'macos)
          (cond
           ((boundp 'ns-system-appearance)
            (or (my/macos-appearance->theme ns-system-appearance) 'leuven))
           ((fboundp 'mac-application-state)
            (pcase (plist-get (mac-application-state) :appearance)
              ("NSAppearanceNameDarkAqua" 'doom-dracula)
              (_ 'leuven)))
           (t 'leuven))
        'leuven))

(custom-theme-set-faces! 'leuven
  '(fringe :background "white")
  '(org-drawer :height 0.2)
  '(org-special-keyword :height 0.8)
  '(org-property-value :height 0.8))

(custom-theme-set-faces! 'doom-dracula
  '(fringe :background "#282A36"))

(defun my/sync-theme-to-macos-appearance (appearance)
  "Sync Doom's active theme to macOS system APPEARANCE (`light' or `dark')."
  (when-let* ((target-theme (my/macos-appearance->theme appearance))
              ((not (equal custom-enabled-themes (list target-theme)))))
    (mapc #'disable-theme custom-enabled-themes)
    (setq doom-theme target-theme)
    (load-theme target-theme t)))

(defun my/macos-theme-switcher-legacy (&rest _)
  "Sync theme for the emacs-mac port appearance change hook."
  (pcase (plist-get (mac-application-state) :appearance)
    ("NSAppearanceNameDarkAqua" (my/sync-theme-to-macos-appearance 'dark))
    ("NSAppearanceNameAqua" (my/sync-theme-to-macos-appearance 'light))))

(when (featurep :system 'macos)
  (cond
   ((boundp 'ns-system-appearance)
    (add-hook 'ns-system-appearance-change-functions
              #'my/sync-theme-to-macos-appearance))
   ((fboundp 'mac-application-state)
    (add-hook 'mac-effective-appearance-change-hook
              #'my/macos-theme-switcher-legacy))))

;;
;;; macOS Modifier Keys

(when (featurep :system 'macos)
  (setq mac-option-modifier 'none
        ns-option-modifier 'none
        mac-right-command-modifier 'meta
        ns-right-command-modifier 'meta))

;;
;;; Evil

(after! evil
  (setq evil-insert-state-cursor '("chartreuse1" box))
  (map! :map evil-normal-state-map
        "C-a" #'evil-numbers/inc-at-pt
        "C-x" #'evil-numbers/dec-at-pt))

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

(when (and (featurep :system 'macos)
           (file-exists-p "/opt/homebrew/share/migemo/utf-8/migemo-dict"))
  (setq migemo-dictionary "/opt/homebrew/share/migemo/utf-8/migemo-dict"))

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
        (:prefix ("f" . "file")
         :desc "Spotlight search (mdfind)" "m" #'my/search-mdfind)))

(defun my/search-onedrive ()
  "Search in ~/onedrive using `consult-ripgrep'."
  (interactive)
  (consult-ripgrep "~/onedrive"))

;;
;;; Spell Checking

(after! ispell
  (setq ispell-local-dictionary-alist
        '((nil "[a-zA-Z]" "[^a-zA-Z]" "'" t ("-d" "en" "--encoding=utf-8") nil utf-8))))

(after! flyspell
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

  (add-hook 'flyspell-mode-hook #'my/flyspell-setup-predicate-h 'append))

;;
;;; DDSKK

(setq default-input-method "japanese-skk"
      skk-j-mode-function-key-usage 'conversion)

(after! skk
  (defadvice! my/skk-fix-extra-jisyo-paths-a (&rest _)
    "Resolve missing SKK dictionary paths under Spacemacs's skk-get-jisyo dir."
    :before #'skk-adjust-user-option
    (let ((fallback-dir (expand-file-name "~/.config/chemacs/spacemacs/private/skk-get-jisyo/")))
      (when (and (boundp 'skk-extra-jisyo-file-list)
                 (file-directory-p fallback-dir))
        (setq skk-extra-jisyo-file-list
              (mapcar (lambda (path)
                        (if (and (stringp path) (not (file-exists-p path)))
                            (let ((candidate (expand-file-name (file-name-nondirectory path)
                                                               fallback-dir)))
                              (if (file-exists-p candidate) candidate path))
                          path))
                      skk-extra-jisyo-file-list))))))

(defun my/skk-enter-insert-state-h ()
  "Enable SKK in latin mode when entering Evil insert state."
  (when (require 'skk nil t)
    (skk-latin-mode-on)))

(defun my/skk-exit-insert-state-h ()
  "Disable SKK when exiting Evil insert state."
  (when (bound-and-true-p skk-mode)
    (skk-mode -1)))

(add-hook 'evil-insert-state-entry-hook #'my/skk-enter-insert-state-h)
(add-hook 'evil-insert-state-exit-hook #'my/skk-exit-insert-state-h)

;;
;;; Org

;; Must be set before `org' loads.
(setq org-directory "~/onedrive"
      +org-capture-notes-file "capture.org"
      org-default-notes-file (expand-file-name "capture.org" org-directory)
      org-agenda-files (list org-directory)
      org-safe-remote-resources
      '("\\`https://fniessen\\.github\\.io/org-html-themes/org/setup/html-theme-bigblow\\.setup\\'"
        "\\`https://fniessen\\.github\\.io/org-html-themes/org/setup/html-theme-readtheorg\\.setup\\'"))

(defconst my/org-drawer-line-re
  "^[ \t]*:[[:alnum:]_@#%+-]+:.*\\(\n\\)"
  "Matches drawer/property lines such as :PROPERTIES:, :DATE: ..., :END:.")

(add-hook! 'org-mode-hook
  (defun my/org-mode-setup-h ()
    "Buffer-local customizations for `org-mode'."
    (setq-local evil-auto-indent nil)
    (make-local-variable 'font-lock-extra-managed-props)
    (cl-pushnew 'line-height font-lock-extra-managed-props)))

(after! org
  (setq org-default-notes-file (expand-file-name "capture.org" org-directory)
        org-startup-indented t
        org-indent-indentation-per-level 0
        org-list-indent-offset 0
        org-agenda-include-diary t
        org-preview-latex-image-directory "/tmp/"
        org-use-sub-superscripts '{}
        org-export-with-drawers '(not "LOGBOOK" "REVIEW_DATA")
        org-list-allow-alphabetical t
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
   `((,my/org-drawer-line-re 1 '(face nil line-height t)))
   'append))

(after! org-superstar
  (setq org-superstar-item-bullet-alist '((?* . ?⁇) (?+ . ?‼) (?- . ?‣))))

;;
;;; Markdown

(after! markdown-mode
  (setq markdown-enable-math t
        markdown-indent-on-enter nil))

;;
;;; Copilot

(use-package! copilot
  :hook (prog-mode . copilot-mode)
  :init
  (setq copilot-install-dir (expand-file-name "copilot" doom-cache-dir))
  :config
  (defun my/copilot-disable-during-ddskk ()
    "Return non-nil when DDSKK is actively converting."
    (and (boundp 'skk-henkan-mode)
         (memq skk-henkan-mode '(on active))))

  (map! :map copilot-completion-map
        "<tab>"   #'copilot-accept-completion
        "TAB"     #'copilot-accept-completion
        "C-<tab>" #'copilot-accept-completion-by-word
        "C-TAB"   #'copilot-accept-completion-by-word
        "M-n"     #'copilot-next-completion
        "M-p"     #'copilot-previous-completion)

  (add-to-list 'copilot-disable-predicates #'my/copilot-disable-during-ddskk)
  (add-to-list 'copilot-disable-display-predicates #'my/copilot-disable-during-ddskk))
