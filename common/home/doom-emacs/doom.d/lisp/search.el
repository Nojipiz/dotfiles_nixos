;;; search.el -*- lexical-binding: t; -*-

;; Search files within the current project
(map! :leader
      :desc "Find file in project"
      "s f" #'projectile-find-file)
