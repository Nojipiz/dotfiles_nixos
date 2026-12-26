;;; search.el -*- lexical-binding: t; -*-

(map! :leader
      :desc "Find file in project"
      "s f" #'projectile-find-file
      :desc "Search project"
      "s t" #'+default/search-project
      :desc "Switch project"
      "s p" #'projectile-switch-project)
