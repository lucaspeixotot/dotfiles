;;; -*- lexical-binding: t; -*-

;;;   ________                                                                           __
;;;  /        |                                                                         /  |
;;;  $$$$$$$$/  _____  ____    ______    _______   _______         _______  __     __  _$$ |_
;;;  $$ |__    /     \/    \  /      \  /       | /       |       /       |/  \   /  |/ $$   |
;;;  $$    |   $$$$$$ $$$$  | $$$$$$  |/$$$$$$$/ /$$$$$$$/       /$$$$$$$/ $$  \ /$$/ $$$$$$/
;;;  $$$$$/    $$ | $$ | $$ | /    $$ |$$ |      $$      \       $$ |       $$  /$$/    $$ | __
;;;  $$ |_____ $$ | $$ | $$ |/$$$$$$$ |$$ \_____  $$$$$$  |      $$ \_____   $$ $$/     $$ |/  |
;;;  $$       |$$ | $$ | $$ |$$    $$ |$$       |/     $$/       $$       |   $$$/      $$  $$/
;;;  $$$$$$$$/ $$/  $$/  $$/  $$$$$$$/  $$$$$$$/ $$$$$$$/         $$$$$$$/     $/        $$$$/

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;
;;; LSP settings
;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

(use-package eldoc-box
  ;; (add-hook 'eglot-managed-mode-hook #'eldoc-box-hover-mode t)
  :bind (("C-c l h" . eldoc-box-help-at-point)))

(use-package eglot
  :straight nil
  ;; Disable events buffer to prevent unbounded memory growth from LSP traffic.
  ;; Set to '(:size 2000000 :format full) temporarily when debugging LSP issues.
  :custom
  (eglot-events-buffer-config '(:size 0 :format full))
  ;; Manual start and useful actions
  :bind (("C-c l e" . eglot)
         ("C-c l d" . eglot-shutdown)
         ("C-c l o" . eglot-code-action-organize-imports)
         ("C-c l f" . eglot-format-buffer)
         ("C-c l a" . eglot-code-actions)
         ("C-c l r" . eglot-rename)))

(use-package dumb-jump
  :custom
  (dumb-jump-force-searcher 'rg)
  :config
  (add-hook 'xref-backend-functions #'dumb-jump-xref-activate))



;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;
;;; Version control
;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

(use-package magit
  :demand t
  :bind (:map project-prefix-map ("m" . magit-project-status))
  :custom
  (magit-ediff-dwim-show-on-hunks t)
  (magit-tramp-pipe-stty-settings 'pty)
  :config
  (add-to-list 'project-switch-commands '(magit-project-status "Magit") t))

(use-package diff-hl
  :config
  (global-diff-hl-mode)
  )

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;
;;; File tree
;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

;;; Treemacs: project file tree sidebar (integrates with project.el natively).
;;; Minimal setup; no icon fonts required. For graphical icons later, add:
;;;   (use-package treemacs-nerd-icons :after treemacs
;;;     :config (treemacs-load-theme "nerd-icons"))
(use-package treemacs
  :defer t
  :bind (("C-x C-n" . treemacs)
         ("C-c 0"   . treemacs-select-window))
  :custom
  (treemacs-width 32)
  (treemacs-follow-after-init t)
  (treemacs-is-never-other-window t)
  :config
  (treemacs-follow-mode t)
  (treemacs-filewatch-mode t)
  (setq treemacs-position 'right)
  (when (executable-find "git")
    (treemacs-git-mode 'simple)))

(use-package treemacs-magit
  :after (treemacs magit))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;
;;; Misc packages
;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;


;;; Display the parent context (function/class/block name)
(use-package breadcrumb
  :init
  (breadcrumb-mode t)
  )

;;; Embark to do everythin you want

(use-package embark
  :bind
  (("C-." . embark-act)         ;; pick some comfortable binding
   ("M-." . embark-dwim)        ;; good alternative: M-.
   ("C-h B" . embark-bindings)) ;; alternative for `describe-bindings'

  :init

  ;; Optionally replace the key help with a completing-read interface
  (setq prefix-help-command #'embark-prefix-help-command)

  ;; Show the Embark target at point via Eldoc. You may adjust the
  ;; Eldoc strategy, if you want to see the documentation from
  ;; multiple providers. Beware that using this can be a little
  ;; jarring since the message shown in the minibuffer can be more
  ;; than one line, causing the modeline to move up and down:

  ;; (add-hook 'eldoc-documentation-functions #'embark-eldoc-first-target)
  ;; (setq eldoc-documentation-strategy #'eldoc-documentation-compose-eagerly)

  :config

  ;; Hide the mode line of the Embark live/completions buffers
  (add-to-list 'display-buffer-alist
               '("\\`\\*Embark Collect \\(Live\\|Completions\\)\\*"
                 nil
                 (window-parameters (mode-line-format . none)))))

;; Consult users will also want the embark-consult package.
(use-package embark-consult
  ;; only need to install it, embark loads it after consult if found
  :hook
  (embark-collect-mode . consult-preview-at-point-mode))

;;; Tabspaces as perspective replacement
(use-package tabspaces
  :hook (after-init . tabspaces-mode) ;; use this only if you want the minor-mode loaded at startup.
  :commands (tabspaces-switch-or-create-workspace
             tabspaces-open-or-create-project-and-workspace)
  :custom
  (tabspaces-use-filtered-buffers-as-default t)
  (tabspaces-default-tab "Default")
  (tabspaces-remove-to-default t)
  (tabspaces-include-buffers '("*scratch*"))
  (tabspaces-initialize-project-with-todo t)
  (tabspaces-todo-file-name "project-todo.org")
  ;; sessions
  (tabspaces-session t)
  (tabspaces-session-auto-restore nil)
  ;; additional options
  (tabspaces-fully-resolve-paths t)  ; Resolve relative project paths to absolute
  (tabspaces-exclude-buffers '("*Messages*" "*Compile-Log*"))  ; Additional buffers to exclude
  (tab-bar-new-tab-choice "*scratch*")

  (defvar tabspaces-command-map
    (let ((map (make-sparse-keymap)))
      (define-key map (kbd "C") 'tabspaces-clear-buffers)
      (define-key map (kbd "b") 'tabspaces-switch-to-buffer)
      (define-key map (kbd "d") 'tabspaces-close-workspace)
      (define-key map (kbd "k") 'tabspaces-kill-buffers-close-workspace)
      (define-key map (kbd "o") 'tabspaces-open-or-create-project-and-workspace)
      (define-key map (kbd "r") 'tabspaces-remove-current-buffer)
      (define-key map (kbd "R") 'tabspaces-remove-selected-buffer)
      (define-key map (kbd "s") 'tabspaces-switch-or-create-workspace)
      (define-key map (kbd "t") 'tabspaces-switch-buffer-and-tab)
      (define-key map (kbd "w") 'tabspaces-show-workspaces)
      (define-key map (kbd "T") 'tabspaces-toggle-echo-area-display)
      map)
    "Keymap for tabspace/workspace commands after `tabspaces-keymap-prefix'.")

  (setq tabspaces-session-project-session-store "~/.emacs.d/tabspaces-sessions")

  :config
  ;; Filter Buffers for Consult-Buffer
  (with-eval-after-load 'consult
    ;; hide full buffer list (still available with "b" prefix)
    (plist-put consult-source-buffer :hidden t)
    (plist-put consult-source-buffer :default nil)
    ;; set consult-workspace buffer list
    (defvar consult--source-workspace
      (list :name     "Workspace Buffers"
            :narrow   ?w
            :history  'buffer-name-history
            :category 'buffer
            :state    #'consult--buffer-state
            :default  t
            :items    (lambda () (consult--buffer-query
                                  :predicate #'tabspaces--local-buffer-p
                                  :sort 'visibility
                                  :as #'buffer-name)))

      "Set workspace buffer list for consult-buffer.")
    (add-to-list 'consult-buffer-sources 'consult--source-workspace))
  )


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;
;;; Auto completion
;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

(use-package corfu
  :custom
  (corfu-quit-no-match 'separator)
  (corfu-cycle t) ;; Enable cycling for `corfu-next/previous'
  (corfu-quit-at-boundary 'separator) ;; Never quit at completion boundary
  ;; (corfu-quit-no-match nil)      ;; Never quit, even if there is no match
  ;; (corfu-preview-current nil)    ;; Disable current candidate preview
  (corfu-preselect 'prompt) ;; Preselect the prompt
  ;; (corfu-on-exact-match 'insert) ;; Configure handling of exact matches

  ;; Enable Corfu only for certain modes. See also `global-corfu-modes'.
  ;; :hook ((prog-mode . corfu-mode)
  ;;        (shell-mode . corfu-mode)
  ;;        (eshell-mode . corfu-mode))

  ;; Use TAB for cycling, default is `corfu-complete'.
  :bind
  (:map corfu-map
        ("TAB" . corfu-next)
        ([tab] . corfu-next)
        ("S-TAB" . corfu-previous)
        ([backtab] . corfu-previous)
        ("M-q" . corfu-quick-complete)
        ("C-q" . corfu-quick-insert)
        ("C-<return>" . corfu-insert)
        )

  :init

  ;; Recommended: Enable Corfu globally.  Recommended since many modes provide
  ;; Capfs and Dabbrev can be used globally (M-/).  See also the customization
  ;; variable `global-corfu-modes' to exclude certain modes.
  (setq tab-always-indent 'complete)
  (setq global-corfu-minibuffer nil)
  ;; Auto-popup ao digitar (precisa para completar #tag do supertag).
  (setq corfu-auto t)
  (global-corfu-mode)

  ;; Corfu 2.x separa o auto-completion em `corfu-auto.el'; ajusta o prefixo
  ;; minimo para 1, assim `#t' ja sugere as tags existentes.
  (with-eval-after-load 'corfu-auto
    (setq corfu-auto-prefix 1))

  ;; Enable optional extension modes:
  (corfu-history-mode)
  (corfu-popupinfo-mode)

  :config
  ;; Free the RET key for less intrusive behavior.
  ;; Option 1: Unbind RET completely
  ;; (keymap-unset corfu-map "RET")
  ;; Option 2: Use RET only in shell modes
  (keymap-set corfu-map "RET" `( menu-item "" nil :filter
                                 ,(lambda (&optional _)
                                    (and (derived-mode-p 'eshell-mode 'comint-mode)
                                         #'corfu-send))))
  ;; Sort by input history (no need to modify `corfu-sort-function').
  (with-eval-after-load 'savehist
    (corfu-history-mode 1)
    (add-to-list 'savehist-additional-variables 'corfu-history)))


;; A few more useful configurations...
(use-package emacs
  :straight nil
  ;; Disable events buffer to prevent unbounded memory growth from LSP traffic.
  ;; Set to '(:size 2000000 :format full) temporarily when debugging LSP issues.
  :custom
  (eglot-events-buffer-config '(:size 0 :format full))
  :custom
  ;; TAB cycle if there are only few candidates
  ;; (completion-cycle-threshold 3)

  ;; Enable indentation+completion using the TAB key.
  ;; `completion-at-point' is often bound to M-TAB.
  (tab-always-indent 'complete)

  ;; Emacs 30 and newer: Disable Ispell completion function.
  ;; Try `cape-dict' as an alternative.
  (text-mode-ispell-word-completion nil)

  ;; Hide commands in M-x which do not apply to the current mode.  Corfu
  ;; commands are hidden, since they are not used via M-x. This setting is
  ;; useful beyond Corfu.
  (read-extended-command-predicate #'command-completion-default-include-p))

;; Add extensions
(use-package cape
  :straight t
  ;; Bind prefix keymap providing all Cape commands under a mnemonic key.
  ;; Press C-c p ? to for help.
  :bind ("M-<tab>" . cape-prefix-map) ;; Alternative key: M-<tab>, `M-prior', M-+
  ;; Alternatively bind Cape commands individually.
  ;; :bind (("C-c p d" . cape-dabbrev)
  ;;        ("C-c p h" . cape-history)
  ;;        ("C-c p f" . cape-file)
  ;;        ...)
  ;; Add to the global default value of `completion-at-point-functions' which is
  ;; used by `completion-at-point'.  The order of the functions matters, the
  ;; first function returning a result wins.  Note that the list of buffer-local
  ;; completion functions takes precedence over the global list.
  :hook ((completion-at-point-functions . cape-abbrev)
         (completion-at-point-functions . cape-dabbrev)
         (completion-at-point-functions . cape-file)
         (completion-at-point-functions . cape-keyword)
         (completion-at-point-functions . cape-history)
         ))

(use-package completion-preview
  :straight nil
  :demand t
  :bind
  ( :map completion-preview-active-mode-map
    ("M-n" . completion-preview-next-candidate)
    ("M-p" . completion-preview-prev-candidate)
    ("M-<return>" . completion-preview-insert)
    ;; This way you can combine it with another interface (like the
    ;; generic Completions buffer or `corfu-mode') to display more
    ;; candidates.
    ("<tab>" . completion-preview-complete))
  :config
  (setq completion-preview-exact-match-only nil)
  (setq completion-preview-commands '(self-insert-command
                                      insert-char
                                      analyze-text-conversion
                                      completion-preview-insert-word
                                      completion-at-point))
  (setq completion-preview-minimum-symbol-length 2)
  (setq completion-preview-idle-delay 0.2)
  (setq completion-preview-ignore-case t)
  (setq completion-preview-sort-function #'identity)

  (global-completion-preview-mode 1))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;
;;; Folds
;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

                                (use-package outline-indent
                                  :commands outline-indent-minor-mode
                                  :custom
                                  (outline-indent-ellipsis " ▼")
                                  )

(use-package treesit-fold
  :commands (treesit-fold-close
             treesit-fold-close-all
             treesit-fold-open
             treesit-fold-toggle
             treesit-fold-open-all
             treesit-fold-mode
             global-treesit-fold-mode
             treesit-fold-open-recursively
             treesit-fold-line-comment-mode)

  :custom
  (treesit-fold-line-count-show t)
  (treesit-fold-line-count-format " ▼")

  :config
  (set-face-attribute 'treesit-fold-replacement-face nil
                      :foreground "#808080"
                      :box nil
                      :weight 'bold)
  ;; Systems and General Purpose
  (add-hook 'c-ts-mode-hook #'treesit-fold-mode)
  (add-hook 'c++-ts-mode-hook #'treesit-fold-mode)
  (add-hook 'java-ts-mode-hook #'treesit-fold-mode)
  (add-hook 'rust-ts-mode-hook #'treesit-fold-mode)
  (add-hook 'go-ts-mode-hook #'treesit-fold-mode)
  (add-hook 'ruby-ts-mode-hook #'treesit-fold-mode)

  ;; Web and Frontend
  (add-hook 'js-ts-mode-hook #'treesit-fold-mode)
  (add-hook 'typescript-ts-mode-hook #'treesit-fold-mode)
  (add-hook 'tsx-ts-mode-hook #'treesit-fold-mode)
  (add-hook 'css-ts-mode-hook #'treesit-fold-mode)
  (add-hook 'html-ts-mode-hook #'treesit-fold-mode)

  ;; Scripting and Infrastructure
  (add-hook 'bash-ts-mode-hook #'treesit-fold-mode)
  (add-hook 'cmake-ts-mode-hook #'treesit-fold-mode)
  (add-hook 'dockerfile-ts-mode-hook #'treesit-fold-mode)

  ;; Data and Configuration
  (add-hook 'json-ts-mode-hook #'treesit-fold-mode)
  (add-hook 'toml-ts-mode-hook #'treesit-fold-mode)
  (add-hook 'yaml-ts-mode-hook #'treesit-fold-mode)

  ;; Third-party
  (add-hook 'kotlin-ts-mode-hook #'treesit-fold-mode)
  (add-hook 'swift-ts-mode-hook #'treesit-fold-mode)
  (add-hook 'elixir-ts-mode-hook #'treesit-fold-mode)
  (add-hook 'zig-ts-mode-hook #'treesit-fold-mode)
  )

(use-package kirigami
  :bind (("C-c z o" . kirigami-open-fold)
         ("C-c z O" . kirigami-open-fold-rec)
         ("C-c z r" . kirigami-open-folds)
         ("C-c z c" . kirigami-close-fold)
         ("C-c z C" . kirigami-close-folds)
         ("C-c z a" . kirigami-toggle-fold))

  :config
  (add-hook 'emacs-lisp-mode-hook #'outline-minor-mode)
  (add-hook 'lisp-interaction-mode-hook #'hs-minor-mode) ; scratch
  (add-hook 'lisp-mode-hook #'outline-minor-mode)
  (add-hook 'conf-mode-hook #'outline-minor-mode)
  (add-hook 'markdown-mode-hook #'outline-minor-mode)
  (add-hook 'diff-mode-hook #'outline-minor-mode)

  ;; Systems and General Purpose
  (add-hook 'c-mode-hook #'hs-minor-mode)
  (add-hook 'c++-mode-hook #'hs-minor-mode)
  (add-hook 'java-mode-hook #'hs-minor-mode)
  (add-hook 'rust-mode-hook #'hs-minor-mode)
  (add-hook 'go-mode-hook #'hs-minor-mode)
  (add-hook 'ruby-mode-hook #'hs-minor-mode)

  ;; Web and Frontend
  (add-hook 'js-mode-hook #'hs-minor-mode)
  (add-hook 'typescript-mode-hook #'hs-minor-mode)
  (add-hook 'css-mode-hook #'hs-minor-mode)

  ;; Scripting, Data, and Infrastructure
  (add-hook 'sh-mode-hook #'hs-minor-mode) ; for bash/shell scripts
  (add-hook 'json-mode-hook #'hs-minor-mode)
  (add-hook 'lua-mode-hook #'hs-minor-mode)
  (add-hook 'nxml-mode-hook #'hs-minor-mode)
  (add-hook 'html-mode-hook #'hs-minor-mode) ; mhtml and html

  ;; Python
  (add-hook 'python-mode-hook #'outline-indent-minor-mode)
  (add-hook 'python-ts-mode-hook #'outline-indent-minor-mode)

  ;; Yaml
  (add-hook 'yaml-mode-hook #'outline-indent-minor-mode)
  (add-hook 'yaml-ts-mode-hook #'outline-indent-minor-mode)

  ;; Haskell
  (add-hook 'haskell-mode-hook #'outline-indent-minor-mode)
  )


(use-package indent-bars
  :custom
  ;; --- Core ---
  (indent-bars-treesit-support t)
  (indent-bars-prefer-character t)

  ;; --- List handling ---
  ;; 'skip = omit deeper bars AND skip bars between nested list levels
  ;; Note: C/C++ note says braces get treated as lists — same for Go
  (indent-bars-no-descend-lists 'skip)

  ;; --- Scope focus (which nodes define a "focus zone") ---
  (indent-bars-treesit-scope
   '((python function_definition class_definition
             for_statement if_statement with_statement
             while_statement)
     (rust   trait_item impl_item macro_definition macro_invocation
             struct_item enum_item mod_item const_item let_declaration
             function_item for_expression if_expression loop_expression
             while_expression match_expression match_arm call_expression
             token_tree token_tree_pattern token_repetition)
     (go     function_declaration method_declaration
             if_statement for_statement
             expression_switch_statement type_switch_statement
             select_statement)))

  ;; --- Wrap detection (prevent extra bars inside these) ---
  (indent-bars-treesit-wrap
   '((python argument_list parameters
             list list_comprehension
             dictionary dictionary_comprehension
             parenthesized_expression subscript)
     (c      argument_list parameter_list
             init_declarator parenthesized_expression)
     (rust   arguments parameters)
     (lua    expression_list function_declaration if_statement
             elseif_statement else_statement while_statement
             for_statement repeat_statement comment)
     (toml   table array comment)
     (yaml   block_mapping_pair comment)
     (go     argument_list parameter_list literal_value
             import_spec_list var_spec_list field_declaration_list
             expression_list)))

  ;; --- Blank line separation at top level ---
  (indent-bars-treesit-ignore-blank-lines-types
   '("module"      ; python
     "source_file" ; go
     ))

  ;; --- Hooks ---
  :hook ((python-base-mode . indent-bars-mode)
         (c-ts-mode        . indent-bars-mode)
         (c++-ts-mode      . indent-bars-mode)
         (rust-ts-mode     . indent-bars-mode)
         (lua-ts-mode      . indent-bars-mode)
         (toml-ts-mode     . indent-bars-mode)
         (yaml-ts-mode     . indent-bars-mode)
         (go-ts-mode       . indent-bars-mode)
         (prog-mode        . indent-bars-mode)))


(use-package envrc
  :straight t
  :hook (after-init . envrc-global-mode))

(use-package dape
  :straight t
  :commands (dape
             dape-breakpoint-toggle
             dape-info
             dape-repl
             dape-quit)
  :custom
  (dape-buffer-window-arrangement 'right)
  (dape-inlay-hints t)
  :bind
  (("C-c d d" . dape)
   ("C-c d b" . dape-breakpoint-toggle)
   ("C-c d q" . dape-quit)
   ("C-c d i" . dape-info)
   ("C-c d r" . dape-repl))
  :config
  ;; ---- Defaults / fallbacks ---------------------------------------
  (defvar my/dape-pytest-default-args
    "-s -vv --capture=no -o log_cli=true --log-cli-level=DEBUG"
    "Fallback pytest options when `PYTEST_DAPE_ARGS' is not set.")

  ;; Optional dir-local override for cwd (kept for flexibility).
  (defvar my/dape-cwd nil
    "Optional cwd override for Dape.  Prefer `PYTEST_CWD' in .envrc.")
  (put 'my/dape-cwd 'safe-local-variable #'stringp)

  ;; ---- cwd resolver ------------------------------------------------
  ;; Precedence: PYTEST_CWD (envrc) > dir-local my/dape-cwd >
  ;; project.el root > dape-cwd > default-directory.
  (defun my/dape-cwd-fn (&optional _config)
    (let* ((env (getenv "PYTEST_CWD"))
           (dir (or (and env (not (string-empty-p env)) env)
                    my/dape-cwd
                    (when-let ((proj (project-current)))
                      (project-root proj))
                    (ignore-errors (dape-cwd))
                    default-directory)))
      (expand-file-name dir)))

  ;; ---- node id (optionally parametrized) ---------------------------
  (defun my/dape-pytest-nodeid (&optional variant)
    (let* ((file (buffer-file-name))
           (defun-name (ignore-errors (python-info-current-defun)))
           (pytest-name (and defun-name
                             (replace-regexp-in-string "\\." "::" defun-name)))
           (id (if (and pytest-name (> (length pytest-name) 0))
                   (format "%s::%s" file pytest-name)
                 file)))
      (if (and variant (> (length variant) 0))
          (format "%s[%s]" id variant)
        id)))

  ;; ---- full :args vector (options from envrc + node id) -----------
  (defun my/dape-pytest-args (&optional variant)
    (let* ((opts-str (or (getenv "PYTEST_DAPE_ARGS")
                         my/dape-pytest-default-args))
           (opts (split-string opts-str "[ \t\n]+" t))
           (nodeid (my/dape-pytest-nodeid variant)))
      (vconcat opts (list nodeid))))

  ;; ---- whole-file :args vector ------------------------------------
  (defun my/dape-pytest-file-args ()
    (let* ((opts-str (or (getenv "PYTEST_DAPE_ARGS")
                         my/dape-pytest-default-args))
           (opts (split-string opts-str "[ \t\n]+" t)))
      (vconcat opts (list (buffer-file-name)))))

  ;; ---- resolve and validate the project Python ---------------------
  (defun my/dape-python-command ()
    "Return the Python executable for the current pytest project.
Prefer PYTEST_CWD/.venv so Dape does not depend on whether envrc has already
updated the current buffer's `exec-path'.  Fall back to a nearest .venv and
then to PATH for projects that do not set PYTEST_CWD."
    (let* ((pytest-cwd (getenv "PYTEST_CWD"))
           (project-venv (and pytest-cwd
                              (expand-file-name ".venv/bin/python" pytest-cwd)))
           (venv-root (locate-dominating-file default-directory ".venv"))
           (nearest-venv (and venv-root
                              (expand-file-name ".venv/bin/python" venv-root))))
      (cond
       ((and project-venv (file-executable-p project-venv)) project-venv)
       ((and nearest-venv (file-executable-p nearest-venv)) nearest-venv)
       ((executable-find "python") (executable-find "python"))
       ((executable-find "python3") (executable-find "python3"))
       (t (user-error "Unable to locate a project Python executable")))))

  (defun my/dape-python-ensure (config)
    (dape-ensure-command config)
    (let ((python (dape-config-get config 'command)))
      (unless (zerop (process-file
                      python nil nil nil "-c" "import debugpy.adapter"))
        (user-error "%s: debugpy is not installed in this environment" python))))

  ;; ---- test at point ----------------------------------------------
  ;; Add a param by editing to (my/dape-pytest-args "pkce") at launch.
  (add-to-list
   'dape-configs
   `(pytest-at-point
     modes (python-mode python-ts-mode)
     ensure my/dape-python-ensure
     command my/dape-python-command
     command-args ("-m" "debugpy.adapter" "--host" "127.0.0.1" "--port" :autoport)
     port :autoport
     :type "python"
     :request "launch"
     :module "pytest"
     :cwd my/dape-cwd-fn
     :args (my/dape-pytest-args)
     :console "internalConsole"
     :redirectOutput t
     :env (:PYTHONUNBUFFERED "1")
     :justMyCode nil
     :showReturnValue t
     :stopOnEntry nil))

  ;; ---- whole file --------------------------------------------------
  (add-to-list
   'dape-configs
   `(pytest-file
     modes (python-mode python-ts-mode)
     ensure my/dape-python-ensure
     command my/dape-python-command
     command-args ("-m" "debugpy.adapter" "--host" "127.0.0.1" "--port" :autoport)
     port :autoport
     :type "python"
     :request "launch"
     :module "pytest"
     :cwd my/dape-cwd-fn
     :args (my/dape-pytest-file-args)
     :console "internalConsole"
     :redirectOutput t
     :env (:PYTHONUNBUFFERED "1")
     :justMyCode nil
     :showReturnValue t
     :stopOnEntry nil)))

(use-package smerge-mode
  :straight nil
  :init
  (setq smerge-command-prefix (kbd "C-c v"))
  :config
  (defhydra hydra-conflicts
    (:color pink :hint nil :post (smerge-auto-leave))
    "
^Move^       ^Keep^               ^Diff^                 ^Other^
^^-----------^^-------------------^^---------------------^^-------
_n_ext       _b_ase               _<_: upper/base        _C_ombine
_p_rev       _u_pper              _=_: upper/lower       _r_esolve
^^           _l_ower              _>_: base/lower        _k_ill current
^^           _a_ll                _R_efine
^^           _RET_: current       _E_diff
"
    ("n" smerge-next)
    ("p" smerge-prev)
    ("b" smerge-keep-base)
    ("u" smerge-keep-upper)
    ("l" smerge-keep-lower)
    ("a" smerge-keep-all)
    ("RET" smerge-keep-current)
    ("\C-m" smerge-keep-current)
    ("<" smerge-diff-base-upper)
    ("=" smerge-diff-upper-lower)
    (">" smerge-diff-base-lower)
    ("R" smerge-refine)
    ("E" smerge-ediff)
    ("C" smerge-combine-with-next)
    ("r" smerge-resolve)
    ("k" smerge-kill-current)
    ("ZZ" (lambda ()
            (interactive)
            (save-buffer)
            (bury-buffer))
     "Save and bury buffer" :color blue)
    ("q" nil "cancel" :color blue))
  :hook (magit-diff-visit-file . (lambda ()
                                   (when smerge-mode
                                     (hydra-conflicts/body))))
  )

(use-package flycheck
  :straight t
  :custom
  (flycheck-fixable-indicator nil)
  :hook (;; (after-init . global-flycheck-mode)
         ;; Show diagnostics inline, next to the code (Error Lens style)
         (after-init . global-flycheck-annotate-mode))
  :config
  (defun my/eglot-shutdown-disable-flycheck ()
    "Disable Flycheck when Eglot stops managing the current buffer."
    (when (and (not (bound-and-true-p eglot--managed-mode))
               (bound-and-true-p flycheck-mode))
      (flycheck-mode -1)))
  (add-hook 'eglot-managed-mode-hook #'my/eglot-shutdown-disable-flycheck)
  ;; Report Eglot's LSP diagnostics through Flycheck
  (global-flycheck-eglot-mode 1)
  (defvar-keymap my-flycheck-map
    :doc "Personal flycheck repeat-map to enhance the error navigation."
    :repeat t
    "n" #'flycheck-next-error
    "p" #'flycheck-previous-error
    "l" #'flycheck-list-errors))


(use-package jira
  :straight (:host github :repo "unmonoqueteclea/jira.el")
  :config
  (setq jira-base-url "https://hpe.atlassian.net")
  (setq jira-username (getenv "JIRA_USERNAME"))
  (setq jira-token (getenv "JIRA_API_TOKEN")))
