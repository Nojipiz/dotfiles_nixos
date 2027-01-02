;;; git.el -*- lexical-binding: t; -*-

(defun +git--ancestor-directories (file)
  "Return the ancestor directories of FILE relative to the repository root."
  (let ((directory (file-name-directory file))
        (directories nil))
    (while directory
      (let ((trimmed-directory (directory-file-name directory)))
        (push trimmed-directory directories)
        (setq directory (file-name-directory trimmed-directory))))
    directories))

(defun +git-tracked-paths (directory)
  "Return (FILES . DIRECTORIES) for git-tracked paths under DIRECTORY.
FILES is a hash table of file paths relative to DIRECTORY.  DIRECTORIES is a
list of relative directories containing tracked files.  Return nil when
DIRECTORY is not inside a git repository."
  (let ((output (with-temp-buffer
                  (and (eq 0 (call-process "git" nil t nil "-C" directory
                                           "ls-files" "-z"))
                       (buffer-string)))))
    (when output
      (let ((files (make-hash-table :test 'equal))
            (directory-table (make-hash-table :test 'equal)))
        (dolist (file (split-string output "\0" t))
          (puthash file t files)
          (dolist (parent-directory (+git--ancestor-directories file))
            (puthash parent-directory t directory-table)))
        (let (directories)
          (maphash (lambda (relative-directory _)
                     (push relative-directory directories))
                   directory-table)
          (cons files directories))))))

;;; Automatic syncing with changes made outside Emacs (e.g. agent-shell)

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
              (ignore-errors (magit-refresh)))))))))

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
