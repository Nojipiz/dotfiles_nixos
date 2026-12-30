;;; ui.el -*- lexical-binding: t; -*-

;; Theme
(setq doom-font (font-spec :family "Fira Code" :size 15 :weight 'semi-light))
(setq doom-theme 'doom-one)

;; Modeline
(setq doom-modeline-workspace-name t
      doom-modeline-height 20)
(custom-set-faces!
  '(mode-line :height 120)
  '(mode-line-active :height 120)
  '(mode-line-inactive :height 120)
  '(solaire-mode-line-face :height 120)
  '(solaire-mode-line-active-face :height 120)
  '(solaire-mode-line-inactive-face :height 120))

;; Dashboard: open project exactly like the SPC p p keybinding
(defun +open-project-from-dashboard (&rest _)
  "Run `projectile-switch-project' with no prefix argument."
  (interactive)
  (let ((current-prefix-arg nil))
    (call-interactively #'projectile-switch-project)))

(when-let* ((section (assoc "Open project" +dashboard-menu-sections)))
  (setcdr section
          (plist-put (cdr section) :action #'+open-project-from-dashboard)))
