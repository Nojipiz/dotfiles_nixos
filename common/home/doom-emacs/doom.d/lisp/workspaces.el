;;; workspaces.el -*- lexical-binding: t; -*-

;; Workspace movement
(map! :n "M-n" #'+workspace/new)
(map! :n "M-h" #'+workspace/switch-left)
(map! :n "M-l" #'+workspace/switch-right)
(map! :n "M-q" #'+workspace/kill)
