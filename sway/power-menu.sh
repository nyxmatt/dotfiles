#!/bin/sh
# Power menu, opened from the sway config

choice=$(printf '%s\n' Lock Logout Suspend Reboot Shutdown | wmenu -i -f 'Iosevka 14' -p 'Power:')

case "$choice" in
    Lock)     waylock ;;
    Logout)   swaymsg exit ;;
    Suspend)  systemctl suspend ;;
    Reboot)   systemctl reboot ;;
    Shutdown) systemctl poweroff ;;
esac
