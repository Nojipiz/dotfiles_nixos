;;; workspaces.el -*- lexical-binding: t; -*-

;; Bind these in `general-override-mode-map' so they take precedence over
;; mode-specific maps (e.g. evil-markdown's M-h/M-l heading promotion/demotion).
(map! :map general-override-mode-map
      :nviemro "M-n" #'+workspace/new
      :nviemro "M-h" #'+workspace/switch-left
      :nviemro "M-l" #'+workspace/switch-right
      :nviemro "M-q" #'+workspace/kill)
