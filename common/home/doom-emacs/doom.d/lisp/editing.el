;;; editing.el -*- lexical-binding: t; -*-

;; Making Doing Emacs Faster
(setq gc-cons-threshold 800000000)
(setq read-process-output-max (* 4096 1024))
(setq company-minimum-prefix-length 1
      company-idle-delay 0.0)

;; Relative line numbers
(setq display-line-numbers-type 'relative)
(add-hook 'prog-mode-hook #'display-line-numbers-mode)
(add-hook 'text-mode-hook #'display-line-numbers-mode)
(add-hook 'conf-mode-hook #'display-line-numbers-mode)

;; Evil escape
(setq-default evil-escape-key-sequence "ii")

;; Window movement
(map! "C-h" #'evil-window-left)
(map! "C-l" #'evil-window-right)
(map! "C-j" #'evil-window-down)
(map! "C-k" #'evil-window-up)

;; Buffer manipulation
(map! :leader
      :desc "Save File"
      "w" #'save-buffer)

(defun +close-buffer-window-local ()
  "Close the current buffer in the selected window only.
If another window still displays it, switch this window to another
buffer instead of killing the shared buffer."
  (interactive)
  (let* ((buffer (current-buffer))
         (other-windows (delq (selected-window)
                              (get-buffer-window-list buffer nil t))))
    (if other-windows
        (let* ((next (seq-filter (lambda (b)
                                   (and (buffer-live-p b) (not (eq b buffer))))
                                 (window-next-buffers)))
               (prev (seq-filter (lambda (b)
                                   (and (buffer-live-p b) (not (eq b buffer))))
                                 (mapcar #'car (window-prev-buffers))))
               (fallback (or (car next)
                             (car prev)
                             (other-buffer buffer t))))
          (if fallback
              (progn
                (switch-to-buffer fallback)
                (set-window-prev-buffers nil
                                         (assq-delete-all buffer (window-prev-buffers)))
                (set-window-next-buffers nil
                                         (delq buffer (window-next-buffers)))
                (force-mode-line-update))
            (delete-window)))
      (kill-buffer buffer))))

(map! :leader
      :desc "Close Buffer"
      "c" #'+close-buffer-window-local)

(defun +close-window-only ()
  "Close the current window without deleting its workspace."
  (interactive)
  (evil-window-delete))

(map! :leader
      :desc "Close Window"
      "q" #'+close-window-only)

;; LSP
(map! :leader
      (:prefix ("l" . "Lsp Actions")
       :desc "Code action"
       "a" #'lsp-execute-code-action
       :desc "Get documentation"
       "d" #'+lookup/documentation
       :desc "List errors"
       "q" #'consult-lsp-diagnostics
       :desc "Rename"
       "r" #'lsp-rename))

(map! :leader
      :desc "Comment Line"
      "/" #'comment-line)
