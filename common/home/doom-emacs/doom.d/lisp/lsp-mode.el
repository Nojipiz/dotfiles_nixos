;;; lsp-mode.el -*- lexical-binding: t; -*-

(map! :leader
      (:prefix ("l" . "Lsp Actions")
       :desc "Code action"
       "a" #'lsp-execute-code-action
       :desc "Get documentation"
       "d" #'+lookup/documentation
       :desc "List errors"
       "q" #'consult-lsp-diagnostics
       :desc "Rename"
       "r" #'lsp-rename))
