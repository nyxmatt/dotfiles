#!/bin/sh
# Run once by sway at login.

export XDG_CURRENT_DESKTOP=sway

# Give systemd and D-Bus the session variables (screen sharing needs this)
dbus-update-activation-environment --systemd DISPLAY WAYLAND_DISPLAY SWAYSOCK XDG_CURRENT_DESKTOP

# Activates graphical-session.target for services that depend on it
systemctl --user restart sway-session.target

# Drop any portal still holding another desktop's environment
systemctl --user try-restart xdg-desktop-portal.service

# Wait up to 10 seconds for a window; quit if Sway has closed
wait_for() {
    tries=0
    while [ "$tries" -lt 300 ]; do
        tree=$(swaymsg -t get_tree 2>/dev/null) || exit 1
        echo "$tree" | grep -q "\"app_id\": *\"$1\"" && return
        tries=$((tries + 1))
        sleep 0.1
    done
}

# Open Firefox in the background, then wait for its window
firefox &
wait_for firefox

# Start the Emacs daemon if it is not running, then open a frame
systemctl --user start emacs.service
emacsclient -cn
