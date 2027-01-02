;;; config.el -*- lexical-binding: t; -*-

(setq user-full-name "Orlando Vargas"
      user-mail-address "nojipiz@gmail.com")

(setq gc-cons-threshold 800000000)
(setq read-process-output-max (* 4096 1024))

(setq org-directory "~/org/")

(load! "lisp/ui")
(load! "lisp/editing")
(load! "lisp/git")
(load! "lisp/magit-refresh")
(load! "lisp/neotree")
(load! "lisp/tabs")
(load! "lisp/workspaces")
(load! "lisp/terminal")
(load! "lisp/search")
(load! "lisp/lsp-mode")
(load! "lisp/agent-shell")
