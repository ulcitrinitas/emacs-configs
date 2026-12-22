;;; early-init.el --- Gerado a partir de Emacs.org -*- lexical-binding: t; -*-
;; NÃO edite este arquivo diretamente: edite Emacs.org e rode org-babel-tangle.

;; Aumenta o limite do GC durante o startup e restaura após carregar
(setq gc-cons-threshold most-positive-fixnum
      gc-cons-percentage 0.6)

;; Evita consultas desnecessárias a file-name-handlers durante o startup
(defvar my/default-file-name-handler-alist file-name-handler-alist)
(setq file-name-handler-alist nil)

(add-hook 'emacs-startup-hook
          (lambda ()
            (setq gc-cons-threshold (* 16 1024 1024) ; 16MB em uso normal
                  gc-cons-percentage 0.1
                  file-name-handler-alist my/default-file-name-handler-alist)))

;; Esconde tool-bar e scroll-bar antes de criar o frame (evita flicker)
(push '(menu-bar-lines . 1) default-frame-alist)
(push '(tool-bar-lines . 0) default-frame-alist)
(push '(vertical-scroll-bars . nil) default-frame-alist)

;; Evita redimensionamento caro do frame ao mudar a fonte
(setq frame-inhibit-implied-resize t)
