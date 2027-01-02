;;; agent-shell.el -*- lexical-binding: t; -*-

(require 'acp)
(require 'agent-shell)

(setq agent-shell-preferred-agent-config 'opencode
      agent-shell-permission-responder-function #'agent-shell-permission-allow-always
      agent-shell-session-restore-verbosity 'full)

(defun +agent-shell--workspace-buffers (buffers)
  "Keep only BUFFERS that belong to the current workspace.
Unassigned buffers are kept, so freshly created shells remain visible
until Doom registers them in the active workspace."
  (if (and (bound-and-true-p persp-mode)
           (fboundp 'persp--buffer-in-persps))
      (seq-filter (lambda (buffer)
                    (or (null (persp--buffer-in-persps buffer))
                        (persp-contain-buffer-p buffer (get-current-persp))))
                  buffers)
    buffers))

(advice-add #'agent-shell-buffers :filter-return #'+agent-shell--workspace-buffers)

(defun +agent-shell-space-or-leader ()
  "Insert a space, or start the Doom leader on read-only text."
  (interactive)
  (if (or buffer-read-only
          (get-text-property (point) 'read-only))
      (let* ((keys (read-key-sequence nil t))
             (binding (lookup-key doom-leader-map keys)))
        (while (keymapp binding)
          (setq keys (vconcat keys (read-key-sequence nil t)))
          (setq binding (lookup-key doom-leader-map keys)))
        (if (commandp binding)
            (call-interactively binding)
          (user-error "Undefined leader key: %s" (key-description keys))))
    (self-insert-command 1)))

(dolist (map '(agent-shell-mode-map
               agent-shell-viewport-edit-mode-map))
  (when (boundp map)
    (evil-define-key* '(insert emacs) (symbol-value map)
      (kbd "SPC") #'+agent-shell-space-or-leader)))

(dolist (map '(agent-shell-mode-map
               agent-shell-viewport-view-mode-map
               agent-shell-viewport-edit-mode-map
               agent-shell-diff-mode-map
               agent-shell-buffer-list-mode-map
               agent-shell-manager-mode-map))
  (when (boundp map)
    (evil-define-key* '(normal visual motion) (symbol-value map)
      (kbd "SPC") doom-leader-map)))

(dolist (map '(agent-shell-viewport-view-mode-map
               agent-shell-diff-mode-map
               agent-shell-buffer-list-mode-map
               agent-shell-manager-mode-map))
  (when (boundp map)
    (evil-define-key* '(insert emacs) (symbol-value map)
      (kbd "SPC") doom-leader-map)))
