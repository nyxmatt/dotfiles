;;; init.el --- nyxmatt's Emacs config  -*- lexical-binding: t; -*-
;;;; Packages ------------------------------------------------------------------

;; GNU ELPA and NonGNU ELPA are on by default; MELPA is added for

(require 'package)
(add-to-list 'package-archives '("melpa" . "https://melpa.org/packages/") t)
(setq package-archive-priorities '(("gnu" . 3) ("nongnu" . 2) ("melpa" . 1)))

;; M-x customize writes go to their own file, not into init.el.
(setq custom-file (locate-user-emacs-file "custom.el"))
(load custom-file 'noerror 'nomessage)

;;;; Look ----------------------------------------------------------------------

(add-to-list 'default-frame-alist '(fullscreen . maximized)) ; start maximized

(add-to-list 'custom-theme-load-path (locate-user-emacs-file "themes"))
(load-theme 'gruber-darker t)

;; Terminal colours (vterm) in Gruber colours instead of Emacs's defaults.
(require 'ansi-color)
(pcase-dolist (`(,name ,color)
               '((black          "#484848")
                 (red            "#f43841")
                 (green          "#73c936")
                 (yellow         "#ffdd33")
                 (blue           "#96a6c8")
                 (magenta        "#9e95c7")
                 (cyan           "#95a99f")
                 (white          "#e4e4ef")
                 (bright-black   "#52494e")
                 (bright-red     "#ff4f58")
                 (bright-green   "#73c936")
                 (bright-yellow  "#ffdd33")
                 (bright-blue    "#96a6c8")
                 (bright-magenta "#9e95c7")
                 (bright-cyan    "#95a99f")
                 (bright-white   "#ffffff")))
  (custom-set-faces
   `(,(intern (format "ansi-color-%s" name))
     ((t (:foreground ,color :background ,color))))))

(blink-cursor-mode 0)                                ; solid cursor
(column-number-mode 1)                                ; line:col in the mode line
(setq ring-bell-function #'ignore
      use-dialog-box nil)                             ; questions in the minibuffer
(pixel-scroll-precision-mode 1)                       ; smooth touchpad scrolling

;; The ThinkPad Fn key sends <WakeUp>; ignore it.
(keymap-global-set "<WakeUp>" #'ignore)
(keymap-global-set "M-<WakeUp>" #'ignore)

;;;; Editing basics ------------------------------------------------------------

(setq-default indent-tabs-mode nil  ; spaces, never tabs (makefile-mode still uses tabs)
              tab-width 4
              fill-column 100)      ; M-q wraps here; the guide is drawn in column 101

;; Relative line numbers in editing buffers only (not PDFs or vterm).
(setq-default display-line-numbers-type 'relative)
(dolist (hook '(prog-mode-hook text-mode-hook conf-mode-hook))
  (add-hook hook #'display-line-numbers-mode))

;; Faint guide just after `fill-column', in code and text (incl. Markdown).
(dolist (hook '(prog-mode-hook text-mode-hook))
  (add-hook hook #'display-fill-column-indicator-mode))
(set-face-attribute 'fill-column-indicator nil
                    :foreground "#282828" :background 'unspecified)

;; "3/17" match counter in C-s; no highlight delay.
(setq isearch-lazy-count t
      lazy-highlight-initial-delay 0)

(setq show-paren-delay 0)

(setq scroll-margin 4
      scroll-conservatively 101
      scroll-preserve-screen-position t)

;; Keep what another app copied in the kill ring before Emacs overwrites it.
(setq save-interprogram-paste-before-kill t)

(setq make-backup-files nil          ; no foo~ files (git is the backup)
      create-lockfiles nil           ; no .#foo symlinks that confuse build tools
      use-short-answers t            ; y/n instead of yes/no
      confirm-kill-emacs #'y-or-n-p)

(global-auto-revert-mode 1)  ; reload files changed on disk
(savehist-mode 1)            ; keep minibuffer history across restarts
(save-place-mode 1)          ; reopen files where you left off

(windmove-default-keybindings)             ; Shift+arrows move between windows

(defun nyx/duplicate-and-follow (&optional n)
  "Duplicate like `duplicate-dwim', then move point to the copy,
keeping the column you were on."
  (interactive "p")
  (let ((col (current-column))
        (line-wise (not (use-region-p))))
    (duplicate-dwim n)
    (when line-wise
      (forward-line n)
      (move-to-column col))))
(keymap-global-set "C-," #'nyx/duplicate-and-follow)

(keymap-global-set "C-j" #'newline)
(keymap-global-set "RET" #'electric-newline-and-maybe-indent)

;;;; Windows and help ----------------------------------------------------------

(setq suggest-key-bindings 4)
;; *Help* and *compilation* share one fixed window at the bottom (40% height).
(add-to-list 'display-buffer-alist
             '("\\*\\(Help\\|compilation\\)\\*"
               (display-buffer-reuse-window display-buffer-in-side-window)
               (side . bottom)
               (slot . 0)
               (window-height . 0.4)))

(setq help-window-select t       ; move the cursor into help windows
      describe-mode-outline nil) ; plain C-h m, no fold arrows

;;;; Sessions ------------------------------------------------------------------

;; Reopen last session's buffers (not its window layout); save without asking.
(setq desktop-save t
      desktop-restore-frames nil
      desktop-load-locked-desktop 'check-pid)
(setq desktop-path (list user-emacs-directory))
(setq desktop-auto-save-timeout 1)
(when (daemonp)
  (desktop-save-mode 1))
;; Save the session whenever Emacs exits, including when systemd stops it.
(add-hook 'kill-emacs-hook
          (lambda ()
            (when desktop-save-mode
              (desktop-save user-emacs-directory))))
;;(setq auto-save-visited-interval 5)  ; save the real file after 5 idle seconds
;;(auto-save-visited-mode 1)

;;;; Whitespace ----------------------------------------------------------------

;; Spaces as a dim "·", tabs as "»", trailing whitespace highlighted.
(use-package whitespace
  :hook ((prog-mode text-mode) . whitespace-mode)
  :custom
  (whitespace-style '(face spaces space-mark tabs tab-mark trailing))
  (whitespace-display-mappings '((space-mark ?\s [?·] [?.])
                                 (tab-mark   ?\t [?» ?\t] [?\\ ?\t])))
  :config
  (set-face-attribute 'whitespace-space nil :foreground "#282828" :background 'unspecified)
  (set-face-attribute 'whitespace-tab   nil :foreground "#282828" :background 'unspecified))

;;Strip trailing whitespace on save, in code buffers only.
(add-hook 'prog-mode-hook
          (lambda () (add-hook 'before-save-hook #'delete-trailing-whitespace nil t)))

;;;; Minibuffer completion -----------------------------------------------------

;; fido-mode: Ido-style completion for every prompt.
;; C-s / C-r cycle, RET accepts, M-j accepts exactly what you typed.
(fido-mode 1)
(which-key-mode 1)

;;;; Dired ---------------------------------------------------------------------

(use-package dired
  :custom
  (dired-listing-switches "-alh --group-directories-first")
  (dired-dwim-target t)                        ; C/R default to the other dired window
  (dired-kill-when-opening-new-dired-buffer t) ; RET on a dir reuses the buffer
  (dired-auto-revert-buffer t)                 ; refresh when you revisit
  (dired-recursive-copies 'always)
  (dired-create-destination-dirs 'ask)
  (dired-vc-rename-file t)                     ; R inside a git repo does `git mv'
  (dired-isearch-filenames 'dwim)              ; C-s matches file names only
  (delete-by-moving-to-trash t)                ; D goes to ~/.local/share/Trash
  (wdired-allow-to-change-permissions t))      ; C-x C-q: edit names and permissions

(use-package dired-x
  :after dired
  :hook (dired-mode . dired-omit-mode)         ; hide dotfiles; C-x M-o toggles
  :config
  (setq dired-omit-files "\\`[.][^.]")         ; dotfiles, but keep . and ..
  ;; & suggests zathura for PDFs, xdg-open for everything else.
  (setq dired-guess-shell-alist-user
        '(("\\.pdf\\'" "zathura")
          (".*" "xdg-open"))))

;;;; Compile -------------------------------------------------------------------

;; In *compilation*: g re-runs; M-g n / M-g p walk the errors.
(setq compilation-scroll-output t
      compilation-ask-about-save t)

(add-hook 'compilation-start-hook
          (lambda (process)
            (when-let* ((window (get-buffer-window (process-buffer process))))
              (select-window window))))

;; C and C++: M-x compile starts bare; C-c C-c  offers cc/g++ with warnings.
(setq compile-command "")

(defun nyx/compile-cc ()
  "Offer a command to compile and run this C or C++ file with flags."
  (interactive)
  (unless buffer-file-name
    (user-error "This buffer is not visiting a file"))
  (unless (derived-mode-p 'c-mode 'c-ts-mode 'c++-mode 'c++-ts-mode)
    (user-error "Not a C or C++ buffer"))
  (let* ((cxx (derived-mode-p 'c++-mode 'c++-ts-mode))
         (src (file-name-nondirectory buffer-file-name))
         (out (shell-quote-argument (file-name-sans-extension src)))
         (cmd (format "%s -Wall -Wextra -Wpedantic -Wshadow -Wconversion -Wformat=2 -Werror -g %s -o %s && ./%s"
                      (if cxx "g++" "cc")
                      (shell-quote-argument src)
                      out out))
         (command (read-shell-command "Compile command: " cmd 'compile-history))
         ;; Keep the normal M-x compile prompt bare afterwards.
         (compile-command compile-command))
    (compile command)))
(with-eval-after-load 'c-ts-mode
  (keymap-set c-ts-base-mode-map "C-c C-c" #'nyx/compile-cc))
(with-eval-after-load 'cc-mode
  (keymap-set c-mode-base-map "C-c C-c" #'nyx/compile-cc))

;; Other languages: M-x compile pre-fills a command per major mode.
(defvar nyx/compile-commands
  '(((python-mode python-ts-mode) . "python3 %")
    ((java-mode java-ts-mode)     . "javac %")
    ((rust-ts-mode)               . "cargo build")
    ((php-ts-mode)                . "php -l %")
    ((csharp-mode csharp-ts-mode) . "dotnet build"))
  "Default compile command per major mode.")

(defun nyx/set-compile-command ()
  "Set a buffer-local `compile-command' from `nyx/compile-commands'."
  (when-let* ((file buffer-file-name)
              (template (cdr (seq-find (lambda (entry) (memq major-mode (car entry)))
                                       nyx/compile-commands))))
    (let ((name (file-name-nondirectory file)))
      (setq-local compile-command
                  (replace-regexp-in-string
                   "%<?"
                   (lambda (match)
                     (shell-quote-argument
                      (if (string= match "%<") (file-name-sans-extension name) name)))
                   template t t)))))
(add-hook 'after-change-major-mode-hook #'nyx/set-compile-command)

;;;; Tree-sitter ---------------------------------------------------------------

;; Use the -ts- mode wherever one exists; offer to build missing grammars.
(use-package treesit
  :custom
  (treesit-enabled-modes t)
  (treesit-auto-install-grammar 'ask))
;;(electric-pair-mode 1)

;; Rust and PHP have no classic mode to switch from, so map their extensions.
(add-to-list 'auto-mode-alist '("\\.rs\\'" . rust-ts-mode))
(add-to-list 'auto-mode-alist '("\\.php\\'" . php-ts-mode))
;; SQL has no built-in tree-sitter mode; .sql uses sql-mode.

(setq c-ts-mode-indent-offset 4           ; default is 2
      c-ts-mode-indent-style 'bsd         ; BSD C style
      python-indent-guess-indent-offset-verbose nil)

(use-package mdview
  :after markdown-mode
  :bind (:map markdown-mode-map ("C-c C-v" . mdview-toggle)))

;;;; Packages that earn their place --------------------------------------------

(use-package magit
  :ensure t
  :bind ("C-x g" . magit-status))

(use-package markdown-mode
  :ensure t
  :mode ("\\.md\\'" . markdown-mode))

(use-package company
  :ensure t
  :custom
  (company-idle-delay 0.2)
  :init
  (global-company-mode))

(use-package yasnippet
  :ensure t
  :custom
  (yas-triggers-in-field nil)
  :init
  (yas-global-mode 1))

(use-package move-text
  :ensure t
  :config
  (global-set-key (kbd "M-p") 'move-text-up)
  (global-set-key (kbd "M-n") 'move-text-down))

(use-package multiple-cursors
  :ensure t
  :bind (("C-S-c C-S-c" . mc/edit-lines)
         ("C->"         . mc/mark-next-like-this)
         ("C-<"         . mc/mark-previous-like-this)
         ("C-c C-<"     . mc/mark-all-like-this)))

;; S-k to Kill subdir after 'i' in dired
(with-eval-after-load 'dired
  (keymap-set dired-mode-map "K" #'dired-kill-subdir))

;; Display no window when program prints to Aync Shell
(add-to-list 'display-buffer-alist
             '("\\*Async Shell Command\\*" display-buffer-no-window))

;; Always start Async Shell in new buffer automatically
(setq async-shell-command-buffer 'new-buffer)

(add-hook 'prog-mode-hook #'display-fill-column-indicator-mode)
(add-hook 'text-mode-hook #'display-fill-column-indicator-mode)
(add-hook 'text-mode-hook #'auto-fill-mode)

;;; Org-mode
(global-set-key (kbd "C-c l") #'org-store-link)
(global-set-key (kbd "C-c a") #'org-agenda)
(global-set-key (kbd "C-c c") #'org-capture)
(setq org-default-notes-file "~/org/todo.org")
(setq org-agenda-templates '(("t" "TODO" entry (file "~/org/todo.org")
                              "* TODO %?")))

(setq epg-pinentry-mode 'loopback)
(setq plstore-cache-passphrase-for-symmetric-encryption t)
(load (locate-user-emacs-file "/home/nyxmatt/.config/emacs/secrets.el") t)
(setq org-agenda-files
      '("/home/nyxmatt/org/todo.org"
        "/home/nyxmatt/org/mathiasnyaaba1@gmail.com.org"))
(setq org-gcal-fetch-file-alist
      '(("mathiasnyaaba1@gmail.com" . "~/org/mathiasnyaaba1@gmail.com.org")))
;;; init.el ends here
