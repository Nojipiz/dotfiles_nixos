;;; lsp-mode.el -*- lexical-binding: t; -*-

(defun +lsp--ignored-directory-p (directory ignored-directories)
  "Return non-nil when DIRECTORY matches any regexp in IGNORED-DIRECTORIES."
  (seq-some (lambda (regexp)
              (string-match-p regexp directory))
            ignored-directories))

(defun +lsp--tracked-directories (directory ignored-directories)
  "Return (t . DIRECTORIES) of git-tracked directories under DIRECTORY.
DIRECTORIES includes DIRECTORY and its tracked subdirectories, excluding
directories matching IGNORED-DIRECTORIES.  Return nil when DIRECTORY is not
inside a git repository."
  (let* ((directory (expand-file-name directory))
         (workspace-directory (directory-file-name directory))
         (tracked-paths (and (not (file-remote-p directory))
                             (file-directory-p directory)
                             (+git-tracked-paths directory))))
    (when tracked-paths
      (let* ((files (car tracked-paths))
             (relative-directories (cdr tracked-paths))
             (absolute-directories
              (mapcar (lambda (relative-directory)
                        (directory-file-name
                         (expand-file-name relative-directory directory)))
                      relative-directories))
             (watchable-directories
              (seq-filter
               (lambda (absolute-directory)
                 (and (file-directory-p absolute-directory)
                      (not (+lsp--ignored-directory-p
                            absolute-directory ignored-directories))))
               absolute-directories)))
        (cons t
              (when (> (hash-table-count files) 0)
                (cons workspace-directory watchable-directories)))))))

(defun +lsp--watch-git-tracked-directories
    (original-function directory ignored-directories &optional visited)
  "Restrict `lsp--all-watchable-directories' to git-tracked directories."
  (let ((git-tracked-directories
         (and (null visited)
              (+lsp--tracked-directories directory ignored-directories))))
    (if git-tracked-directories
        (cdr git-tracked-directories)
      (funcall original-function directory ignored-directories visited))))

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
