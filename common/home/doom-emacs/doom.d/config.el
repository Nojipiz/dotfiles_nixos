;;; config.el -*- lexical-binding: t; -*-

(setq user-full-name "Orlando Vargas"
      user-mail-address "nojipiz@gmail.com")

(setq org-directory "~/org/")

(load! "lisp/theme")
(load! "lisp/editing")
(load! "lisp/ui")
(load! "lisp/workspaces")
(load! "lisp/terminal")
(load! "lisp/search")
(load! "lisp/agent-shell")
