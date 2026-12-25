;;; ui.el -*- lexical-binding: t; -*-

;; Workspace name in modeline
(setq doom-modeline-workspace-name t)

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
                               vterm-mode
                               eshell-mode))
(global-tab-line-mode 1)
(map! :n "H" #'tab-line-switch-to-prev-tab
      :n "S-h" #'tab-line-switch-to-prev-tab
      :n "L" #'tab-line-switch-to-next-tab
      :n "S-l" #'tab-line-switch-to-next-tab)
