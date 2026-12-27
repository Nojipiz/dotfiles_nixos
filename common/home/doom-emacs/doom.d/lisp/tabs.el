;;; tabs.el -*- lexical-binding: t; -*-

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

(after! magit
  (map! :map magit-mode-map
        :n "H" #'tab-line-switch-to-prev-tab
        :n "S-h" #'tab-line-switch-to-prev-tab
        :n "L" #'tab-line-switch-to-next-tab
        :n "S-l" #'tab-line-switch-to-next-tab))
