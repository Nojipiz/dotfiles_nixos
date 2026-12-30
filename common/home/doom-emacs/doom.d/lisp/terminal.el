;;; terminal.el -*- lexical-binding: t; -*-

;; Vterm
(setq vterm-shell (or (executable-find "fish") shell-file-name))

(defun +new-vterm ()
  "Open a new vterm session in a new buffer in the current window."
  (interactive)
  (require 'vterm)
  (let ((buffer (generate-new-buffer vterm-buffer-name)))
    (switch-to-buffer buffer)
    (vterm-mode)
    buffer))

(map! :n "C-t" #'+new-vterm)
(map! :leader
      :desc "Toggle Terminal"
      "o t" #'+vterm/toggle
      :desc "Open Terminal Here"
      "o T" #'+vterm/here)

(after! vterm
  (evil-define-key* '(insert normal) vterm-mode-map
    (kbd "C-h") #'evil-window-left
    (kbd "C-j") #'evil-window-down
    (kbd "C-k") #'evil-window-up
    (kbd "C-l") #'evil-window-right
    (kbd "M-h") #'+workspace/switch-left
    (kbd "M-l") #'+workspace/switch-right
    (kbd "C-t") #'+new-vterm)
  (evil-define-key* 'normal vterm-mode-map
    (kbd "H") #'tab-line-switch-to-prev-tab
    (kbd "S-h") #'tab-line-switch-to-prev-tab
    (kbd "L") #'tab-line-switch-to-next-tab
    (kbd "S-l") #'tab-line-switch-to-next-tab))

;; Lazygit
(defun +lazygit ()
  "Open lazygit in a vterm buffer at the current project root."
  (interactive)
  (require 'vterm)
  (let* ((lazygit (or (executable-find "lazygit")
                      (user-error "lazygit executable not found")))
         (default-directory (or (doom-project-root) default-directory))
         (vterm-shell (shell-quote-argument lazygit))
         (buffer-name (format "*lazygit: %s*" (abbreviate-file-name default-directory))))
    (if-let* ((buffer (get-buffer buffer-name)))
        (pop-to-buffer-same-window buffer)
      (vterm buffer-name))))

(map! :leader
      :desc "Open lazygit"
      "g g" #'+lazygit)
