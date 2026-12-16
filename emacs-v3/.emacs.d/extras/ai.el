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


;;; Eca
(use-package eca
  :straight (eca :host github :repo "editor-code-assistant/eca-emacs" :branch "master")
  :config
  (setq eca-extra-args '("--log-level" "debug"))
  (setq eca-extra-args '("--verbose"))
)

;; Chats / sessions / projects on top of ECA (personal package).
(use-package eca-desk
  :straight (eca-desk :host github :repo "lucaspeixotot/eca-desk" :branch "main")
  :after eca
  :bind (("C-c a e c" . eca-desk-chat)
         ("C-c a e o" . eca-desk-open)
         ("C-c a e p" . eca-desk-new-project)
         ("C-c a e s" . eca-desk-new-session)
         ("C-c a e r" . eca-desk-reference-chat)
         ("C-c a e R" . eca-desk-add-repo)
         ("C-c a e f" . eca-desk-add-local-folder)
         ("C-c a e e" . eca-desk-export-chat))
  :custom
  (eca-desk-git-ssh-hosts '(("personal" . "personal-github.com")
                            ("hpe" . "hpe-github.com"))))

(use-package gptel
  :straight (gptel :host github :repo "karthink/gptel" :branch "master")
  :custom
  (gptel-expert-commands t)
  (gptel-default-mode 'org-mode)
  :config
  (setf (alist-get 'org-mode gptel-prompt-prefix-alist) "@user\n")
  (setf (alist-get 'org-mode gptel-response-prefix-alist) "@assistant\n")
  (gptel-make-deepseek "PersonalDeepseek" ;Any name you want
    :stream t                             ;for streaming responses
    :key (getenv "DEEPSEEK_API_KEY_EMACS") ;can be a function that returns the key
    ;; :request-params '(:thinking (:type "disabled"))
    ) ;disable thinking mode: avoids "reasoning_content" 400 on multi-turn/tool calls
  (gptel-make-gh-copilot "Copilot")
  )

(use-package gptel-agent
  :straight (gptel-agent :host github :repo "karthink/gptel-agent" :branch "master")
  :config
  (advice-add 'gptel-agent--fontify-block :override 'ignore)
  ;; GLP SDLC marketplace: design-workflow agents and skills.
  ;; Agents dir: files are read directly (non-recursive) as agent definitions.
  (let ((glp-workflow "~/glcp/glp-sdlc-marketplace/plugins/glp-design-workflow/"))
    (when (file-directory-p glp-workflow)
      (add-to-list 'gptel-agent-dirs (expand-file-name "agents/" glp-workflow))
      ;; Skills dir: scanned recursively for */SKILL.md.
      (add-to-list 'gptel-agent-skill-dirs (expand-file-name "skills/" glp-workflow))))
  ;; Personal skills directory. Each skill is a sub-folder containing a
  ;; SKILL.md file (see https://agentskills.io).
  (add-to-list 'gptel-agent-skill-dirs "~/custom_skills/")
  ;; Personal agents directory (files read non-recursively). Skip if absent.
  (when (file-directory-p "~/custom_agents/")
    (add-to-list 'gptel-agent-dirs "~/custom_agents/"))
  (gptel-agent-update)
  ;; Register personal agents as gptel presets so they can be used directly
  ;; (via gptel-menu or the @name cookie). Skip if missing.
  (dolist (agent-name '("concursos-tutor"
                        "concursos-resumo"
                        "concursos-skillmaker"
                        "concursos-questoes"
                        "concursos-cardify"
                        "concursos-card-explain"
                        "elisp-tutor"
                        "english-refine"))
    (when-let* ((agent (assoc-default agent-name gptel-agent--agents nil nil)))
      (apply #'gptel-make-preset (intern agent-name) agent)))
  )

;; Straight
(use-package gptel-preset-collection
  :straight (:host github :repo "karthink/gptel-preset-collection")
  :after gptel)

(use-package mcp
  :straight t
  :config
  (setq mcp-hub-servers
        `(("mcp-atlassian" . (:command "uvx"
                                       :args ("mcp-atlassian")
                                       :env (:JIRA_URL "https://hpe.atlassian.net/"
                                                       :JIRA_USERNAME ,(getenv "JIRA_USERNAME")
                                                       :JIRA_API_TOKEN ,(getenv "JIRA_API_TOKEN")
                                                       :CONFLUENCE_URL "https://hpe.atlassian.net/wiki"
                                                       :CONFLUENCE_USERNAME ,(getenv "CONFLUENCE_USERNAME")
                                                       :CONFLUENCE_API_TOKEN ,(getenv "CONFLUENCE_API_TOKEN")
                                                       :SSL_CERT_FILE "/etc/ssl/certs/ca-certificates.crt"
                                                       :REQUEST_CA_BUNDLE "/etc/ssl/certs/ca-certificates.crt")))
          ("github" . (:command "docker"
                                :args ("run"
                                       "-i"
                                       "--rm"
                                       "-e"
                                       "GITHUB_PERSONAL_ACCESS_TOKEN"
                                       "-e"
                                       "GITHUB_HOST"
                                       "ghcr.io/github/github-mcp-server")
                                :env (:GITHUB_PERSONAL_ACCESS_TOKEN ,(getenv "GITHUB_PERSONAL_ACCESS_TOKEN")
                                                                    :GITHUB_HOST , (or (getenv "GITHUB_HOST") "https://github.com"))))))
  (require 'gptel-integrations))

;; Straight
(use-package gptel-inline
  :straight (:host github :repo "karthink/gptel-inline")
  :after gptel)

;;; Emacs server: os comandos bin/agent-ui, bin/agent-workflow e
;;; bin/agent-workspace chegam ao Emacs via emacsclient.
(server-start)

(use-package agent-shell
  :straight t
  :config
  ;; DeepSeek Harness é o agente padrão do agent-shell. O profile
  ;; `acp-enhanced` (bundle dsh-acp-enhanced) expõe preset por sessão
  ;; (`agent_preset`), modelo/effort e permission preset no ACP; o profile
  ;; `acp` oficial não tem seletor de preset. Ver ~/.dsh/profiles/acp-enhanced.
  (setq agent-shell-preferred-agent-config 'deepseek)
  (setq agent-shell-deepseek-acp-command
        '("dsh" "--profile" "acp-enhanced"))
  ;; Reaproveita a chave já usada pelo gptel (DEEPSEEK_API_KEY_EMACS) e a
  ;; repassa como DEEPSEEK_API_KEY ao processo `dsh --profile acp-enhanced`.
  ;; (O profile usa a rota deepseek-account via ~/.dsh/.credentials.yaml;
  ;; a chave fica disponível para rotas deepseek-official.)
  (setq agent-shell-deepseek-authentication
        (agent-shell-deepseek-make-authentication
         :api-key (lambda () (getenv "DEEPSEEK_API_KEY_EMACS")))))

;;; dsh-emacs: cliente HTTP/WebSocket do DSH (perfil web, porta 3080).
;;; Alternativa ao agent-shell para o estudo: fala com a API HTTP do `dsh web`,
;;; então consegue selecionar preset por sessão (ver `dsh-emacs-default-preset`).
;;; Requer o servidor `dsh web` rodando (`dsh-emacs-server-auto-start` nil).
(let ((dsh-emacs-dir (expand-file-name "~/.emacs.d/extras/local/dsh-emacs")))
  (when (file-directory-p dsh-emacs-dir)
    (add-to-list 'load-path dsh-emacs-dir)
    (require 'dsh-emacs)
    (setq dsh-emacs-base-url "http://127.0.0.1:3080"
          dsh-emacs-server-auto-start nil)))

;;; dsh-emacs-bridge: ponte two-way Emacs ↔ `dsh web` (perfil web, porta 3080).
;;; É um plugin no DSH + pacote Emacs (dsh-bridge), que espelha a web UI e
;;; renderiza LaTeX (\(...\) / $$...$$) em SVG via MathJax no DSH-View.
;;; Requer o plugin `dsh-emacs-bridge` instalado no DSH e o `dsh web` rodando.
(let ((dsh-bridge-dir (expand-file-name "~/.emacs.d/extras/local/dsh-emacs-bridge/emacs")))
  (when (file-directory-p dsh-bridge-dir)
    (add-to-list 'load-path dsh-bridge-dir)
    (require 'dsh-bridge)
    ;; Renderiza também o $...$ inline (padrão só reconhece \(...\) e $$...$$).
    (add-to-list 'dsh-bridge-view-latex-delimiters 'inline-dollar)))

;; Ajudante: renderiza o turno atual do DSH-View num buffer `md-mode'
;; (tabelas como widgets + math), sem tocar no bridge.  Atalho: `C-c v' no View.
(defun my/dsh-view-in-md-mode ()
  "Render the current DSH-View turn in a separate `md-mode' buffer.
Copies the View's raw Markdown into a new buffer and runs `md-mode' +
`md-mode-render', giving md-mode's rendered tables (TextUI widgets) and
math.  The DSH-View itself is left untouched."
  (interactive)
  (unless (derived-mode-p 'dsh-bridge-view-mode)
    (user-error "Not in a DSH-View buffer"))
  (require 'md-mode)
  (let ((source (buffer-substring-no-properties (point-min) (point-max)))
        (buf (get-buffer-create "*dsh-md*")))
    (with-current-buffer buf
      ;; O render anterior deixa o buffer read-only; libera antes de reescrever.
      (setq buffer-read-only nil)
      (erase-buffer)
      (insert source)
      (md-mode)
      (md-mode-render)
      (goto-char (point-min)))
    (pop-to-buffer buf)))

(with-eval-after-load 'dsh-bridge
  (define-key dsh-bridge-view-mode-map (kbd "C-c v") #'my/dsh-view-in-md-mode))

;;; vui: biblioteca declarativa de UI (d12frosted/vui.el) usada pelo agent-ui.
(use-package vui
  :straight t)

;;; Agent UI: canvas que os agentes usam para mostrar progresso, tabelas,
;;; diffs, diagramas e perguntas, sob a conversa de cada sessão do agent-shell.
;;; Precisa de bin/, skills/ e assets/ — por isso a recipe com :files.
(use-package agent-ui
  :straight (agent-ui :host github :repo "smyrgeorge/agent-ui"
                      :files (:defaults "bin" "skills" "assets"))
  :after agent-shell
  :config
  (agent-ui-mode 1))

;;; Agent workflow: o trabalho de uma issue em jobs e passos (estilo GitHub
;;; Actions), alguns passos sendo um agente. Precisa de bin/, skills/ e starters/.

;; O agent-workflow não conhece o dsh: o pool usa `agent-workflow-kind', que é
;; `claude-code' por padrão. Registramos o `deepseek' como mais um kind.
;; Fora do Claude Code, `tools'/`deny' do arquivo do agente NÃO viram opções
;; automáticas: quem responde os pedidos de permissão é a função abaixo, que
;; instala um respondedor na sessão do pool. Ele aprova só leitura (fora de
;; caminhos sensíveis) e o comando que encerra o step; o resto pergunta a você.
(defvar my/agent-workflow-dsh-deny-regexp
  "\\.agent-workflow/\\|\\.ssh/\\|\\.gnupg/\\|id_rsa\\|\\.env\\|credentials"
  "Caminhos que o respondedor do dsh nunca aprova sozinho.")

(defun my/agent-workflow-dsh-responder (permission)
  "Responde pedidos de permissão do dsh nas sessões do pool do agent-workflow."
  (let* ((call (alist-get :tool-call permission))
         (kind (alist-get :kind call))
         (title (or (alist-get :title call) ""))
         (safe (or (member kind '("read" "search" "fetch"))
                   (string-match-p "agent-workflow[[:space:]]+done" title))))
    (when (and safe
               (not (string-match-p my/agent-workflow-dsh-deny-regexp title)))
      (when-let* ((choice (seq-find
                           (lambda (option)
                             (equal (alist-get :kind option) "allow_once"))
                           (alist-get :options permission))))
        (funcall (alist-get :respond permission) (alist-get :option-id choice))
        t))))

(defun my/agent-workflow-dsh-rules (_rules)
  "Instala `my/agent-workflow-dsh-responder' na sessão que está começando."
  (setq-local agent-shell-permission-responder-function
              #'my/agent-workflow-dsh-responder))

(use-package agent-workflow
  :straight (agent-workflow :host github :repo "smyrgeorge/agent-workflow"
                            :files (:defaults "bin" "skills" "starters"))
  :after agent-ui
  :config
  ;; dsh/DeepSeek como kind do pool (e default para os starters, que não
  ;; dizem `kind:').
  (add-to-list 'agent-workflow-kinds
               '(deepseek :config agent-shell-deepseek-make-agent-config))
  (setq agent-workflow-kind 'deepseek)
  (setq agent-workflow-session-rules-function #'my/agent-workflow-dsh-rules)
  (agent-workflow-mode 1))

;;; Agent workspace: um "crew" de agentes no mesmo projeto, cada um no seu
;;; git worktree. Precisa de bin/ e starters/. As issues vêm do Beads (bd).
(use-package agent-workspace
  :straight (agent-workspace :host github :repo "smyrgeorge/agent-workspace"
                             :files (:defaults "bin" "starters"))
  :after agent-ui
  :config
  ;; dsh/DeepSeek também no crew. `agent-workspace-kinds' só é definido quando
  ;; `agent-workspace-session' carrega (no primeiro uso), daí o after-load —
  ;; um add-to-list antes disso apagaria os kinds default.
  (setq agent-workspace-kind 'deepseek)
  (setq agent-workspace-session-rules-function #'my/agent-workflow-dsh-rules)
  (with-eval-after-load 'agent-workspace-session
    (add-to-list 'agent-workspace-kinds
                 '(deepseek :config agent-shell-deepseek-make-agent-config)))
  (agent-workspace-mode 1))

;; ====== C-c a: prefixo de IA (tudo numa árvore só, visível no which-key) ======
;; Espelha o padrão do smyrgeorge/doom: teclas globais só para "abrir/entrar";
;; o resto vive nos buffers/modos de cada pacote (canvas, pane de run, app da
;; crew), que já trazem seus próprios bindings.
(define-prefix-command 'my/ai-map)
(global-set-key (kbd "C-c a") 'my/ai-map)

;; --- gptel (realocado para dentro do prefixo) ---
(define-key my/ai-map (kbd "n") 'gptel)
(define-key my/ai-map (kbd "s") 'gptel-send)
(define-key my/ai-map (kbd "r") 'gptel-rewrite)
(define-key my/ai-map (kbd "m") 'gptel-menu)
(define-key my/ai-map (kbd "a") 'gptel-add)
(define-key my/ai-map (kbd "i") 'gptel-inline)
(define-key my/ai-map (kbd "b") 'dsh-bridge)

(define-prefix-command 'my/ai-context-map)
(define-key my/ai-map (kbd "c") 'my/ai-context-map)
(define-key my/ai-context-map (kbd "a") 'gptel-context-add)
(define-key my/ai-context-map (kbd "f") 'gptel-context-add-file)
(define-key my/ai-context-map (kbd "R") 'gptel-context-remove-all)

;; --- o: abrir (espelha o "SPC o" do autor) ---
(define-prefix-command 'my/ai-open-map)
(define-key my/ai-map (kbd "o") 'my/ai-open-map)
(define-key my/ai-open-map (kbd "c") 'agent-shell)
(define-key my/ai-open-map (kbd "C") 'agent-shell-new-shell)
(define-key my/ai-open-map (kbd "u") 'agent-ui-open-dashboard)
(define-key my/ai-open-map (kbd "U") 'agent-ui-open-dashboard-here)
(define-key my/ai-open-map (kbd "w") 'agent-workspace-open)
(define-key my/ai-open-map (kbd "W") 'agent-workspace-open-here)

;; --- w: workflow ---
(define-prefix-command 'my/ai-workflow-map)
(define-key my/ai-map (kbd "w") 'my/ai-workflow-map)
(define-key my/ai-workflow-map (kbd "t") 'agent-workflow-run-ticket)
(define-key my/ai-workflow-map (kbd "T") 'agent-workflow-run-task)
(define-key my/ai-workflow-map (kbd "r") 'agent-workflow-run)
(define-key my/ai-workflow-map (kbd "l") 'agent-workflow-list)
(define-key my/ai-workflow-map (kbd "c") 'agent-workflow-check)
(define-key my/ai-workflow-map (kbd "d") 'agent-workflow-dry-run)

;; --- d: diagnóstico ---
(define-key my/ai-map (kbd "d") 'agent-ui-doctor)

;; --- dentro de uma sessão do agente ---
(with-eval-after-load 'agent-shell
  (define-key agent-shell-mode-map (kbd "C-c C-q") 'agent-ui-goto-question)
  (define-key agent-shell-mode-map (kbd "C-c u")   'agent-ui-pane-toggle)
  (define-key agent-shell-mode-map (kbd "C-c w")   agent-workspace-session-map))
