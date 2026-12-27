;;; agent-shell.el -*- lexical-binding: t; -*-

(require 'acp)
(require 'agent-shell)

(setq agent-shell-preferred-agent-config 'opencode
      agent-shell-permission-responder-function #'agent-shell-permission-allow-always)
