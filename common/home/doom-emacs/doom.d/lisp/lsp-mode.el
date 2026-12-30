;;; lsp-mode.el -*- lexical-binding: t; -*-

;; LSP file watchers: only watch directories containing git-tracked files, so
;; untracked build output and dependencies don't trigger the large-repository
;; warning or waste inotify watches.
(defun +lsp--git-tracked-directories (dir ignored-directories)
  "Return (t . DIRECTORIES) when DIR is in a git repository, nil otherwise.
DIRECTORIES are DIR and the subdirectories containing git-tracked files,
excluding paths matching IGNORED-DIRECTORIES."
  (let ((dir (expand-file-name dir)))
    (unless (or (file-remote-p dir)
                (not (file-directory-p dir)))
      (with-temp-buffer
        (when (eq 0 (call-process "git" nil t nil "-C" dir "ls-files" "-z"))
          (let ((root (directory-file-name dir))
                (files (split-string (buffer-string) "\0" t))
                (dirs (make-hash-table :test 'equal)))
            (when files
              (puthash root t dirs))
            (dolist (file files)
              (let ((relative (file-name-directory file)))
                (while relative
                  (let ((full (directory-file-name
                               (expand-file-name relative dir))))
                    (when (and (not (string= full root))
                               (file-directory-p full)
                               (not (seq-some (lambda (regexp)
                                                (string-match-p regexp full))
                                              ignored-directories)))
                      (puthash full t dirs)))
                  (setq relative (file-name-directory
                                  (directory-file-name relative))))))
            (let (result)
              (maphash (lambda (key _) (push key result)) dirs)
              (cons t result))))))))

(defun +lsp--watch-git-tracked-directories
    (fn dir ignored-directories &optional visited)
  "Restrict `lsp--all-watchable-directories' to git-tracked directories."
  (if (null visited)
      (if-let* ((tracked (+lsp--git-tracked-directories dir ignored-directories)))
          (cdr tracked)
        (funcall fn dir ignored-directories visited))
    (funcall fn dir ignored-directories visited)))

(after! lsp-mode
  (advice-add #'lsp--all-watchable-directories
              :around #'+lsp--watch-git-tracked-directories))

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
