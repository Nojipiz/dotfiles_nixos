;;; ui.el -*- lexical-binding: t; -*-

;; Workspace name in modeline
(setq doom-modeline-workspace-name t)

;; Dashboard: open project exactly like the SPC p p keybinding
(defun +open-project-from-dashboard (&rest _)
  "Run `projectile-switch-project' with no prefix argument."
  (interactive)
  (let ((current-prefix-arg nil))
    (call-interactively #'projectile-switch-project)))

(when-let* ((section (assoc "Open project" +dashboard-menu-sections)))
  (setcdr section
          (plist-put (cdr section) :action #'+open-project-from-dashboard)))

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
  (map! :map neotree-mode-map
        :n "v" (neotree-make-executor
                :file-fn #'+neotree-open-file-vertical-split)
        :n "s" (neotree-make-executor
                :file-fn #'+neotree-open-file-horizontal-split)))

;; Tabs (per-window)
(require 'tab-line)
(setq tab-line-tabs-function #'tab-line-tabs-fixed-window-buffers
      tab-line-tab-name-function #'tab-line-tab-name-truncated-buffer
      tab-line-tab-name-truncated-max 24
      tab-line-exclude-modes '(completion-list-mode
                               +dashboard-mode
                               +doom-dashboard-mode
                               neotree-mode
                               term-mode
                               eshell-mode))
(global-tab-line-mode 1)
(map! :n "H" #'tab-line-switch-to-prev-tab
      :n "S-h" #'tab-line-switch-to-prev-tab
      :n "L" #'tab-line-switch-to-next-tab
      :n "S-l" #'tab-line-switch-to-next-tab)
