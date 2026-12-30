;;; ui.el -*- lexical-binding: t; -*-

;; Theme
(setq doom-font (font-spec :family "JetBrainsMono Nerd Font" :size 12 :weight 'regular))
(setq doom-theme 'doom-one)

;; Modeline
(setq doom-modeline-workspace-name t
      doom-modeline-height 20)
(custom-set-faces!
  '(mode-line :height 117)
  '(mode-line-active :height 117)
  '(mode-line-inactive :height 117)
  '(solaire-mode-line-face :height 117)
  '(solaire-mode-line-active-face :height 117)
  '(solaire-mode-line-inactive-face :height 117))

;; Dashboard: open project exactly like the SPC p p keybinding
(defun +open-project-from-dashboard (&rest _)
  "Run `projectile-switch-project' with no prefix argument."
  (interactive)
  (let ((current-prefix-arg nil))
    (call-interactively #'projectile-switch-project)))

(when-let* ((section (assoc "Open project" +dashboard-menu-sections)))
  (setcdr section
          (plist-put (cdr section) :action #'+open-project-from-dashboard)))
