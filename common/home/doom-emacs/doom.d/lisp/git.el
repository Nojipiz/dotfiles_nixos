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
