;;; modal.el --- Personal meow configuration -*- lexical-binding: t; -*-

;; (use-package meow
;;   :config
;;   (defun meow-setup ()
;;     (setq meow-cheatsheet-layout meow-cheatsheet-layout-qwerty)
;;     (meow-motion-define-key
;;      '("j" . meow-next)
;;      '("k" . meow-prev)
;;      '("<escape>" . ignore))
;;     (meow-leader-define-key
;;      ;; Use SPC (0-9) for digit arguments.
;;      '("1" . meow-digit-argument)
;;      '("2" . meow-digit-argument)
;;      '("3" . meow-digit-argument)
;;      '("4" . jinx-correct)
;;      ;; '("4" . meow-digit-argument)
;;      '("5" . meow-digit-argument)
;;      '("6" . meow-digit-argument)
;;      '("7" . meow-digit-argument)
;;      '("8" . meow-digit-argument)
;;      '("9" . meow-digit-argument)
;;      '("0" . meow-digit-argument)
;;      '("/" . meow-keypad-describe-key)
;;      '("?" . meow-cheatsheet))
;;     (meow-normal-define-key
;;      '("0" . meow-end-of-thing)
;;      '("9" . meow-beginning-of-thing)
;;      '("8" . meow-expand-8)
;;      '("7" . meow-expand-7)
;;      '("6" . meow-expand-6)
;;      '("5" . meow-expand-5)
;;      '("4" . meow-expand-4)
;;      '("3" . meow-expand-3)
;;      '("2" . meow-expand-2)
;;      '("1" . meow-expand-1)
;;      '("-" . negative-argument)
;;      '(";" . meow-reverse)
;;      '("," . meow-inner-of-thing)
;;      '("." . meow-bounds-of-thing)
;;      ;; '("[" . meow-beginning-of-thing)
;;      ;; '("]" . meow-end-of-thing)
;;      '("a" . meow-append)
;;      '("A" . meow-open-below)
;;      '("b" . meow-back-word)
;;      '("B" . meow-back-symbol)
;;      '("c" . meow-change)
;;      '("d" . meow-delete)
;;      '("D" . meow-backward-delete)
;;      '("e" . meow-next-word)
;;      '("E" . meow-next-symbol)
;;      '("f" . meow-find)
;;      '("g" . meow-cancel-selection)
;;      '("G" . meow-grab)
;;      '("h" . meow-left)
;;      '("H" . meow-left-expand)
;;      ;; '("H" . windmove-swap-states-left)
;;      '("i" . meow-insert)
;;      '("I" . meow-open-above)
;;      '("j" . meow-next)
;;      '("J" . meow-next-expand)
;;      ;; '("J" . windmove-swap-states-down)
;;      '("k" . meow-prev)
;;      '("K" . meow-prev-expand)
;;      ;; '("K" . windmove-swap-states-up)
;;      '("l" . meow-right)
;;      '("L" . meow-right-expand)
;;      ;; '("L" . windmove-swap-states-right)
;;      '("m" . meow-join)
;;      '("n" . meow-search)
;;      '("o" . meow-block)
;;      '("O" . meow-to-block)
;;      '("p" . meow-yank)
;;      '("q" . meow-quit)
;;      '("Q" . meow-goto-line)
;;      '("r" . meow-replace)
;;      '("R" . meow-swap-grab)
;;      '("s" . meow-kill)
;;      '("S" . embrace-commander)
;;      '("t" . meow-till)
;;      '("u" . undo-fu-only-undo)
;;      '("U" . undo-fu-only-redo)
;;      ;; '("u" . better-scroll-down-half)
;;      ;; '("U" . better-scroll-up-half)
;;      '("v" . meow-visit)
;;      '("w" . meow-mark-word)
;;      '("W" . meow-mark-symbol)
;;      '("x" . meow-line)
;;      '("X" . meow-goto-line)
;;      '("y" . meow-save)
;;      '("Y" . meow-sync-grab)
;;      '("z" . meow-pop-selection)
;;      '("'" . repeat)
;;      '("<escape>" . ignore)))
;;   (meow-setup)
;;   (add-hook 'ghostel-mode-hook
;;           (lambda ()
;;             (meow-mode -1)))
;;   (add-hook 'magit-mode-hook
;;           (lambda ()
;;             (meow-mode -1)))
;;   (add-hook 'eca-chat-mode-hook
;;             (lambda ()
;;               (meow-mode -1)))
;;   (meow-global-mode 1)
;;   )

(use-package key-chord
  :after god-mode
  :config
  ;; (key-chord-define-global "fd" 'god-mode-all)
  (setq key-chord-typing-detection nil)
  (key-chord-mode 1))


;; (use-package repeat-fu
;;   :straight t
;;   :commands (repeat-fu-mode repeat-fu-execute)
;;   :config
;;   (setq repeat-fu-preset 'meow)
;;   :hook
;;   ((meow-mode)
;;    .
;;    (lambda ()
;;      (when (and (not (minibufferp)) (not (derived-mode-p 'special-mode)))
;;        (repeat-fu-mode)
;;        (define-key meow-normal-state-keymap (kbd "C-0") 'repeat-fu-execute)
;;        (define-key meow-insert-state-keymap (kbd "C-0") 'repeat-fu-execute)))))


(use-package god-mode
  :init
  (setq god-mode-enable-function-key-translation nil)
  :config
  (global-set-key (kbd "<escape>") #'god-mode-all)
  (define-key god-local-mode-map (kbd "i") #'god-local-mode)
  (define-key god-local-mode-map (kbd ".") #'repeat)
  (require 'god-mode-isearch)
  (define-key isearch-mode-map (kbd "<escape>") #'god-mode-isearch-activate)
  (define-key god-mode-isearch-map (kbd "<escape>") #'god-mode-isearch-disable)
  (global-set-key (kbd "C-x C-1") #'delete-other-windows)
  (global-set-key (kbd "C-x C-2") #'split-window-below)
  (global-set-key (kbd "C-x C-3") #'split-window-right)
  (global-set-key (kbd "C-x C-0") #'delete-window)

  (define-key god-local-mode-map (kbd "[") #'backward-paragraph)
  (define-key god-local-mode-map (kbd "]") #'forward-paragraph)

  ;; Update cursor
  (defun my-god-mode-update-cursor ()
    (setq cursor-type (if (or god-local-mode buffer-read-only)
                          'box
                        'bar)))
  (add-hook 'god-mode-enabled-hook #'my-god-mode-update-cursor)
  (add-hook 'god-mode-disabled-hook #'my-god-mode-update-cursor)
  )

(provide 'modal)
