;;; neotree.el -*- lexical-binding: t; -*-

;; NeoTree: reveal current file when opening
(defun +neotree-toggle-find-current-file ()
  "Toggle NeoTree, revealing the current file when opening it."
  (interactive)
  (require 'neotree)
  (if (neo-global--window-exists-p)
      (neotree-hide)
    (+neotree/find-this-file)))

(map! :leader
      :desc "Open Neotree"
      "e" #'+neotree-toggle-find-current-file)

(defun +neotree--reset-window-tabs (window)
  "Clear inherited buffer history and tab state from WINDOW."
  (set-window-prev-buffers window nil)
  (set-window-next-buffers window nil)
  (set-window-parameter window 'tab-line-buffers nil)
  (set-window-parameter window 'tab-line-cache nil)
  (set-window-parameter window 'tab-line-hscroll nil)
  (force-window-update window))

(defun +neotree--open-file-in-split (full-path side)
  "Open FULL-PATH in a new split on SIDE without inheriting current tabs."
  (select-window (get-mru-window))
  (let ((window (if (eq side 'right)
                    (split-window-right)
                  (split-window-below))))
    (select-window window)
    (+neotree--reset-window-tabs window)
    (find-file full-path)
    (+neotree--reset-window-tabs window)))

(defun +neotree-open-file-vertical-split (full-path _arg)
  "Open FULL-PATH in a clean vertical split."
  (+neotree--open-file-in-split full-path 'right))

(defun +neotree-open-file-horizontal-split (full-path _arg)
  "Open FULL-PATH in a clean horizontal split."
  (+neotree--open-file-in-split full-path 'below))

(defvar-local +neotree--show-untracked-p nil)
(defvar-local +neotree--git-cache-root nil)
(defvar-local +neotree--git-cache nil)

(defun +neotree--root-directory ()
  "Return the current NeoTree root directory."
  (when neo-buffer--start-node
    (file-name-as-directory (expand-file-name neo-buffer--start-node))))

(defun +neotree--invalidate-git-cache ()
  "Forget cached git file list for this NeoTree buffer."
  (setq +neotree--git-cache-root nil
        +neotree--git-cache nil))

(defun +neotree--build-git-cache (root-directory)
  "Return (FILES . DIRECTORIES) of git-tracked paths under ROOT-DIRECTORY."
  (when-let* ((tracked-paths (+git-tracked-paths root-directory)))
    (let ((files (car tracked-paths))
          (directories (make-hash-table :test 'equal)))
      (dolist (directory (cdr tracked-paths))
        (puthash directory t directories))
      (cons files directories))))

(defun +neotree--current-git-cache ()
  "Return the git cache for the current NeoTree root."
  (let ((root-directory (+neotree--root-directory)))
    (unless (and root-directory
                 (equal +neotree--git-cache-root root-directory))
      (setq +neotree--git-cache-root root-directory
            +neotree--git-cache (and root-directory
                                     (+neotree--build-git-cache
                                      root-directory))))
    +neotree--git-cache))

(defun +neotree--git-tracked-node-p (node)
  "Return non-nil if NODE is git-tracked or if the root is not a git repo."
  (let ((cache (+neotree--current-git-cache))
        (root-directory (+neotree--root-directory)))
    (if (or (null root-directory) (null cache))
        t
      (let* ((relative-path (file-relative-name (expand-file-name node)
                                                root-directory))
             (files (car cache))
             (directories (cdr cache)))
        (if (string-prefix-p ".." relative-path)
            t
          (or (gethash relative-path files)
              (and (file-directory-p node)
                   (gethash (directory-file-name relative-path)
                            directories))))))))

(defun +neotree--git-tracked-filter (original-filter node)
  "Apply ORIGINAL-FILTER to NODE, then hide nodes not tracked by git."
  (let ((visible-node (funcall original-filter node)))
    (when (and visible-node
               (or +neotree--show-untracked-p
                   (+neotree--git-tracked-node-p node)))
      visible-node)))

(defun +neotree-toggle-git-untracked ()
  "Toggle showing files and directories not tracked by git."
  (interactive)
  (setq +neotree--show-untracked-p (not +neotree--show-untracked-p))
  (message "NeoTree: %s non-git-tracked files"
           (if +neotree--show-untracked-p "showing" "hiding"))
  (neo-buffer--refresh t))

(after! neotree
  (custom-set-faces!
    '(neo-root-dir-face :height 1.0)
    '(neo-dir-link-face :height 1.0)
    '(neo-file-link-face :height 1.0)
    '(neo-expand-btn-face :height 1.0)
    '(neo-banner-face :height 1.0)
    '(neo-header-face :height 1.0))
  (advice-add #'neo-buffer--refresh :before #'+neotree--invalidate-git-cache)
  (advice-add #'neo-util--hidden-path-filter :around #'+neotree--git-tracked-filter)
  (map! :map neotree-mode-map
        :n "G" #'+neotree-toggle-git-untracked
        :n "v" (neotree-make-executor
                :file-fn #'+neotree-open-file-vertical-split)
        :n "s" (neotree-make-executor
                :file-fn #'+neotree-open-file-horizontal-split)))
