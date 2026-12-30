;;; early-init.el --- runs before the first frame is drawn  -*- lexical-binding: t; -*-
;; Turn the GUI chrome off here, before the frame exists, so it never flashes.
(menu-bar-mode 0)
(tool-bar-mode 0)
(scroll-bar-mode 0)

;; Font for every frame. Tsoding uses Iosevka-20; change the number to taste.
(add-to-list 'default-frame-alist '(font . "Iosevka-20"))

;; Packages are natively compiled in the background on first install;
;; don't pop up a *Warnings* window for their compiler chatter.
(setq native-comp-async-report-warnings-errors 'silent)

(setq inhibit-startup-screen t)

;;; early-init.el ends here
