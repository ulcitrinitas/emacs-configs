;; -*- lexical-binding: t; -*-
;;; init.el --- Gerado a partir de config.org -*- lexical-binding: t; -*-
;; NÃO edite este arquivo diretamente: edite config.org e rode org-babel-tangle.

(require 'package)

(setq package-archives '(("melpa" . "https://melpa.org/packages/")
                         ("org" . "https://orgmode.org/elpa/")
                         ("elpa" . "https://elpa.gnu.org/packages/")))

(package-initialize)
(unless package-archive-contents
  (package-refresh-contents))

;; Initialize use-package on non-Linux platforms
(unless (package-installed-p 'use-package)
  (package-install 'use-package))

(require 'use-package)
(setq use-package-always-ensure t)

;; The default is 800 kilobytes.  Measured in bytes.
(setq gc-cons-threshold (* 50 1000 1000))

(defun efs/display-startup-time ()
  (message "Emacs loaded in %s with %d garbage collections."
           (format "%.2f seconds"
                   (float-time
                     (time-subtract after-init-time before-init-time)))
           gcs-done))

(add-hook 'emacs-startup-hook #'efs/display-startup-time)

;; esconder itens da interface
(menu-bar-mode 1)
(tool-bar-mode -1)
(scroll-bar-mode -1)

;; (setq inhibt-startup-screen t)
(setq inhibit-startup-message t)

(set-face-attribute 'default nil :family "JetBrainsMono Nerd Font Mono" :height 120)

;; Tema padrão
(load-theme 'wombat t)

;; Quebra de linha automática em texto
(global-visual-line-mode 1)

;; Fechar parênteses automaticamente
(electric-pair-mode t)

;; Mostrar número das linhas
(global-display-line-numbers-mode 1)

;; troca o tipo de lista do buffer
(global-set-key [remap list-buffers] 'ibuffer)

;; destaque da linha atual
(global-hl-line-mode -1)

;; alertas visuais
(setq visible-bell t)

;; espaçamento das bordas laterais
(set-fringe-mode 10)

;; tipo do cursor
(setq-default cursor-type 'bar)

;; texto substitui a seleção
(delete-selection-mode t)

(setq mouse-wheel-scroll-amount '(2 ((shift) . 1)) ;; duas linhas por vez
      mouse-wheel-progressive-speed nil ;; não acelera a rolagem
      mouse-wheel-follow-mouse 't ;; rola a janela sob o mouse
      scroll-step 1 ;; rola uma linha com o teclado
      )

(use-package emacs
  :ensure nil
  :init
  ;; Cria os diretórios se não existirem
  (let ((backup-dir (expand-file-name "emacs/backups/" "~/.cache"))
        (auto-save-dir (expand-file-name "emacs/auto-save/" "~/.cache")))
    (make-directory backup-dir t)
    (make-directory auto-save-dir t)
    (setq backup-directory-alist `(("." . ,backup-dir))
          auto-save-file-name-transforms `((".*" ,auto-save-dir t))))
  :custom
  (create-lockfiles nil)       ; desativa os .#arquivo
  (backup-by-copying t)        ; copia em vez de renomear
  (version-control t)          ; backups numerados
  (kept-new-versions 5)
  (kept-old-versions 2)
  (delete-old-versions t))

(which-key-mode t)
(which-key-setup-side-window-right)

(defun debmx-new-buffer ()
  "Cria um novo buffer `sem nome`"
  (interactive) ;; funções disponiveis no emacs ou um comando personalizavel
  (let ((debmx/buf (generate-new-buffer "sem nome")))
    (switch-to-buffer debmx/buf)
    (funcall initial-major-mode)
    (setq buffer-offer-save t)
    debmx/buf))

(dolist (mode '(term-mode-hook
                shell-mode-hook
                treemacs-mode-hook
                eshell-mode-hook
		vterm-mode-hook))
  (add-hook mode (lambda () (display-line-numbers-mode 0))))

(use-package auto-package-update
  :custom
  (auto-package-update-interval 7)
  (auto-package-update-prompt-before-update t)
  (auto-package-update-hide-results t)
  :config
  (auto-package-update-maybe)
  (auto-package-update-at-time "09:00"))

(use-package doom-themes
  :init (load-theme 'doom-tokyo-night t))

(use-package all-the-icons)

(use-package doom-modeline
  :init (doom-modeline-mode t)
  :custom ((doom-modeline-height 15)) )

;; Enable Vertico.
(use-package vertico
  :custom
  ;; (vertico-scroll-margin 0) ;; Different scroll margin
  (vertico-count 10) ;; Show more candidates
  ;; (vertico-resize t) ;; Grow and shrink the Vertico minibuffer
  (vertico-cycle t) ;; Enable cycling for `vertico-next/previous'
  :init
  (vertico-mode))

;; Persist history over Emacs restarts. Vertico sorts by history position.
(use-package savehist
  :init
  (savehist-mode))

;; Emacs minibuffer configurations.
(use-package emacs
  :custom
  ;; Enable context menu. `vertico-multiform-mode' adds a menu in the minibuffer
  ;; to switch display modes.
  (context-menu-mode t)
  ;; Support opening new minibuffers from inside existing minibuffers.
  (enable-recursive-minibuffers t)
  ;; Hide commands in M-x which do not work in the current mode.  Vertico
  ;; commands are hidden in normal buffers. This setting is useful beyond
  ;; Vertico.
  (read-extended-command-predicate #'command-completion-default-include-p)
  ;; Do not allow the cursor in the minibuffer prompt
  (minibuffer-prompt-properties
   '(read-only t cursor-intangible t face minibuffer-prompt)))

(use-package orderless
  :custom
  ;; Configure a custom style dispatcher (see the Consult wiki)
  ;; (orderless-style-dispatchers '(+orderless-consult-dispatch orderless-affix-dispatch))
  ;; (orderless-component-separator #'orderless-escapable-split-on-space)
  (completion-styles '(orderless basic))
  (completion-category-overrides '((file (styles partial-completion))))
  (completion-category-defaults nil) ;; Disable defaults, use our settings
  (completion-pcm-leading-wildcard t)) ;; Emacs 31: partial-completion behaves like substring

(use-package marginalia
  :ensure t
  :config
  (marginalia-mode))

(use-package embark
  :ensure t

  :bind
  (("C-." . embark-act)         ;; pick some comfortable binding
   ("C-;" . embark-dwim)        ;; good alternative: M-.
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

  ;; Add Embark to the mouse context menu. Also enable `context-menu-mode'.
  ;; (context-menu-mode 1)
  ;; (add-hook 'context-menu-functions #'embark-context-menu 100)

  :config

  ;; Hide the mode line of the Embark live/completions buffers
  (add-to-list 'display-buffer-alist
               '("\\`\\*Embark Collect \\(Live\\|Completions\\)\\*"
                 nil
                 (window-parameters (mode-line-format . none)))))

(use-package consult
  ;; Replace bindings. Lazily loaded by `use-package'.
  :bind (;; C-c bindings in `mode-specific-map'
         ("C-c M-x" . consult-mode-command)
         ("C-c h" . consult-history)
         ("C-c k" . consult-kmacro)
         ("C-c m" . consult-man)
         ("C-c i" . consult-info)
         ([remap Info-search] . consult-info)
         ;; C-x bindings in `ctl-x-map'
         ("C-x M-:" . consult-complex-command)     ;; orig. repeat-complex-command
         ("C-x b" . consult-buffer)                ;; orig. switch-to-buffer
         ("C-x 4 b" . consult-buffer-other-window) ;; orig. switch-to-buffer-other-window
         ("C-x 5 b" . consult-buffer-other-frame)  ;; orig. switch-to-buffer-other-frame
         ("C-x t b" . consult-buffer-other-tab)    ;; orig. switch-to-buffer-other-tab
         ("C-x r b" . consult-bookmark)            ;; orig. bookmark-jump
         ("C-x p b" . consult-project-buffer)      ;; orig. project-switch-to-buffer
         ;; Custom M-# bindings for fast register access
         ("M-#" . consult-register-load)
         ("M-'" . consult-register-store)          ;; orig. abbrev-prefix-mark (unrelated)
         ("C-M-#" . consult-register)
         ;; Other custom bindings
         ("M-y" . consult-yank-pop)                ;; orig. yank-pop
         ;; M-g bindings in `goto-map'
         ("M-g e" . consult-compile-error)
         ("M-g r" . consult-grep-match)
         ("M-g f" . consult-flymake)               ;; Alternative: consult-flycheck
         ("M-g g" . consult-goto-line)             ;; orig. goto-line
         ("M-g M-g" . consult-goto-line)           ;; orig. goto-line
         ("M-g o" . consult-outline)               ;; Alternative: consult-org-heading
         ("M-g m" . consult-mark)
         ("M-g k" . consult-global-mark)
         ("M-g i" . consult-imenu)
         ("M-g I" . consult-imenu-multi)
         ;; M-s bindings in `search-map'
         ("M-s d" . consult-find)                  ;; Alternative: consult-fd
         ("M-s c" . consult-locate)
         ("M-s g" . consult-grep)
         ("M-s G" . consult-git-grep)
         ("M-s r" . consult-ripgrep)
         ("M-s l" . consult-line)
         ("M-s L" . consult-line-multi)
         ("M-s k" . consult-keep-lines)
         ("M-s u" . consult-focus-lines)
         ;; Isearch integration
         ("M-s e" . consult-isearch-history)
         :map isearch-mode-map
         ("M-e" . consult-isearch-history)         ;; orig. isearch-edit-string
         ("M-s e" . consult-isearch-history)       ;; orig. isearch-edit-string
         ("M-s l" . consult-line)                  ;; needed by consult-line to detect isearch
         ("M-s L" . consult-line-multi)            ;; needed by consult-line to detect isearch
         ;; Minibuffer history
         :map minibuffer-local-map
         ("M-s" . consult-history)                 ;; orig. next-matching-history-element
         ("M-r" . consult-history))                ;; orig. previous-matching-history-element

  ;; The :init configuration is always executed (Not lazy)
  :init

  ;; Tweak the register preview for `consult-register-load',
  ;; `consult-register-store' and the built-in commands.  This improves the
  ;; register formatting, adds thin separator lines, register sorting and hides
  ;; the window mode line.
  (advice-add #'register-preview :override #'consult-register-window)
  (setq register-preview-delay 0.5)

  ;; Use Consult to select xref locations with preview
  (setq xref-show-xrefs-function #'consult-xref
        xref-show-definitions-function #'consult-xref)

  ;; Configure other variables and modes in the :config section,
  ;; after lazily loading the package.
  :config

  ;; Optionally configure preview. The default value
  ;; is 'any, such that any key triggers the preview.
  ;; (setq consult-preview-key 'any)
  ;; (setq consult-preview-key "M-.")
  ;; (setq consult-preview-key '("S-<down>" "S-<up>"))
  ;; For some commands and buffer sources it is useful to configure the
  ;; :preview-key on a per-command basis using the `consult-customize' macro.
  (consult-customize
   consult-theme :preview-key '(:debounce 0.2 any)
   consult-ripgrep consult-git-grep consult-grep consult-man
   consult-bookmark consult-recent-file consult-xref
   consult-source-bookmark consult-source-file-register
   consult-source-recent-file consult-source-project-recent-file
   ;; :preview-key "M-."
   :preview-key '(:debounce 0.4 any))

  ;; Optionally configure the narrowing key.
  ;; Both < and C-+ work reasonably well.
  (setq consult-narrow-key "<") ;; "C-+"

  ;; Optionally make narrowing help available in the minibuffer.
  ;; You may want to use `embark-prefix-help-command' or which-key instead.
  ;; (keymap-set consult-narrow-map (concat consult-narrow-key " ?") #'consult-narrow-help)
)


;; Consult users will also want the embark-consult package.
(use-package embark-consult
  :ensure t) ; only need to install it, embark loads it after consult if found

;; magit
(use-package magit
  :commands magit-status
  :custom
  (magit-display-buffer-function #'magit-display-buffer-same-window-except-diff-v1))

;; NOTE: Make sure to configure a GitHub token before using this package!
;; - https://magit.vc/manual/forge/Token-Creation.html#Token-Creation
;; - https://magit.vc/manual/ghub/Getting-Started.html#Getting-Started
;; (use-package forge
;; :after magit)

(use-package neotree
  :ensure t
  :bind ("<f8>" . neotree-toggle) ;; Abre/fecha com a tecla F8
  :config
  ;; Mostra ícones se você tiver o pacote 'all-the-icons' instalado,
  ;; caso contrário, usa setas simples.
  (setq neo-theme (if (display-graphic-p) 'icons 'arrow))
  
  ;; Faz o neotree acompanhar o arquivo do buffer atual
  (setq neo-smart-open t)
  
  ;; Ajusta a largura da janela do neotree
  (setq neo-window-width 30)
  
  ;; Opcional: abre o neotree sempre na raiz do projeto (se usar Projectile)
  ;; (setq projectile-switch-project-action 'neotree-projectile-action)
)

(use-package evil-nerd-commenter
  :bind ("M-/" . evilnc-comment-or-uncomment-lines))

(use-package company
  :ensure t
  :hook (after-init . global-company-mode)
  :custom
  (company-idle-delay 0.1)             ; Tempo em segundos para abrir o menu
  (company-minimum-prefix-length 1)    ; Número mínimo de letras para sugerir
  (company-selection-wrap-around t)    ; Volta ao início ao chegar no fim da lista
  (company-tooltip-align-annotations t)) ; Alinha anotações à direita no menu

(use-package company-box
  :ensure t
  :after company
  :hook (company-mode . company-box-mode)
  )

(use-package rainbow-delimiters
  :hook (prog-mode . rainbow-delimiters-mode))

(use-package vterm
  :commands vterm
  :config
    (setq term-prompt-regexp "^[^#$%>\n]*[#$%>] *")  ;; Set this to match your custom shell prompt
  ;;(setq vterm-shell "zsh")                       ;; Set this to customize the shell to launch
    (setq vterm-max-scrollback 10000)
    :bind
    ("C-'" . vterm)
 )

(use-package rust-mode
  :ensure t)

(use-package elixir-mode
  :ensure t)

(use-package flycheck
  :hook (prog-mode . flycheck-mode))

(use-package eglot
  :ensure nil
  :hook (
	 (python-mode . eglot-ensure)
	 (js-mode . eglot-ensure)
	 (rust-mode . eglot-ensure)
	 (elixir-mode . eglot-ensure)))

(use-package org
  :ensure nil
  :config
  (setq org-startup-indented t
        org-hide-emphasis-markers t
        org-src-fontify-natively t
        org-src-tab-acts-natively t
        org-edit-src-content-indentation 0)
  (require 'org-tempo)  ; <el + TAB insere bloco emacs-lisp
  (add-to-list 'org-structure-template-alist '("el" . "src emacs-lisp")))

(use-package org-bullets
  :hook (org-mode . org-bullets-mode))

(use-package toc-org
  :ensure t
  :hook (org-mode . toc-org-mode)
  )

(use-package org-roam
  :ensure t
  :custom
  ;; Define onde suas notas ficarão salvas
  (org-roam-directory (file-truename "~/Documentos/roam"))
  
  ;; Faz o autocompletar funcionar em qualquer lugar (útil para links)
  (org-roam-completion-everywhere t)
  
  :bind (("C-c n l" . org-roam-buffer-toggle) ;; Abre o painel de backlinks
         ("C-c n f" . org-roam-node-find)     ;; Busca ou cria uma nota
         ("C-c n g" . org-roam-graph)         ;; Gera o grafo de conexões
         ("C-c n i" . org-roam-node-insert)   ;; Insere link para outra nota
         ("C-c n c" . org-roam-capture)       ;; Captura rápida
         ;; Opcional: atalho para notas diárias (dailies)
         ("C-c n j" . org-roam-dailies-capture-today))
  
  :config
  ;; Mantém o banco de dados SQLite atualizado automaticamente ao salvar
  (org-roam-db-autosync-mode)
  
  ;; Melhora a visualização do buffer de backlinks (se usar Org-roam v2)
  (setq org-roam-node-display-template
        (concat "${title:*} " (propertize "${tags:10}" 'face 'org-tag))))
(custom-set-variables
 ;; custom-set-variables was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 '(package-selected-packages
   '(all-the-icons auto-package-update company-box doom-modeline
		   doom-themes elixir-mode embark-consult
		   evil-nerd-commenter flycheck marginalia neotree
		   orderless org-bullets org-roam rainbow-delimiters
		   rust-mode toc-org treemacs-evil
		   treemacs-icons-dired treemacs-magit treemacs-persp
		   treemacs-projectile treemacs-tab-bar vertico vterm)))
(custom-set-faces
 ;; custom-set-faces was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 )
