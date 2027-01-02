;;; magit-refresh.el -*- lexical-binding: t; -*-

(setq auto-revert-use-notify t
      auto-revert-interval 1)
(global-auto-revert-mode +1)

(after! magit
  (setq +magit-auto-revert nil))

(defcustom +magit-auto-refresh-interval 2
  "Seconds between automatic refreshes of visible Magit buffers."
  :type 'number
  :group 'magit)

(defun +magit-auto-refresh-visible-buffers ()
  "Refresh visible Magit buffers so their state matches the filesystem."
  (unless (or (active-minibuffer-window)
              (bound-and-true-p transient--prefix))
    (dolist (buffer (delete-dups
                     (mapcar #'window-buffer (window-list nil 'no-minibuf))))
      (when (buffer-live-p buffer)
        (with-current-buffer buffer
          (when (and (derived-mode-p 'magit-mode)
                     (not (derived-mode-p 'magit-process-mode)))
            (let ((magit-pre-refresh-hook nil))
              (condition-case error
                  (magit-refresh)
                (error
                 (message "+magit-auto-refresh: %s"
                          (error-message-string error)))))))))))

(defvar +magit-auto-refresh-timer nil)

(define-minor-mode +magit-auto-refresh-mode
  "Globally refresh visible Magit buffers periodically."
  :global t
  :group 'magit
  (if +magit-auto-refresh-mode
      (setq +magit-auto-refresh-timer
            (run-with-timer 0 +magit-auto-refresh-interval
                            #'+magit-auto-refresh-visible-buffers))
    (when +magit-auto-refresh-timer
      (cancel-timer +magit-auto-refresh-timer)
      (setq +magit-auto-refresh-timer nil))))

(+magit-auto-refresh-mode +1)
