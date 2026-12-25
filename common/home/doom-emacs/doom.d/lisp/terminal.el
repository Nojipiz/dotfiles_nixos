;;; terminal.el -*- lexical-binding: t; -*-

;; Terminal
(setq vterm-shell (or (executable-find "fish") shell-file-name))
(map! :n "C-t" #'+vterm/toggle)
(map! :leader
      :desc "Toggle Terminal"
      "o t" #'+vterm/toggle
      :desc "Open Terminal Here"
      "o T" #'+vterm/here)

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
