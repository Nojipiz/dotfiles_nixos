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

(after! neotree
  (custom-set-faces!
    '(neo-root-dir-face :height 1.0)
    '(neo-dir-link-face :height 1.0)
    '(neo-file-link-face :height 1.0)
    '(neo-expand-btn-face :height 1.0)
    '(neo-banner-face :height 1.0)
    '(neo-header-face :height 1.0))
  (map! :map neotree-mode-map
        :n "v" (neotree-make-executor
                :file-fn #'+neotree-open-file-vertical-split)
        :n "s" (neotree-make-executor
                :file-fn #'+neotree-open-file-horizontal-split)))
