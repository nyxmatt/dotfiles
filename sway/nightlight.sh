#!/bin/sh
# Night light: warms the screen from sunset to sunrise (Accra).
# Usage: nightlight.sh start | warmer | cooler | toggle

state=${XDG_STATE_HOME:-$HOME/.local/state}/nightlight-temp
mkdir -p "$(dirname "$state")"
temp=$(cat "$state" 2>/dev/null || echo 4000)

run() {
    pkill -x wlsunset
    wlsunset -l 5.6 -L -0.2 -t "$temp" -T 6500 >/dev/null 2>&1 &
}

case $1 in
    start)
        run ;;
    warmer|cooler)
        [ "$1" = warmer ] && temp=$((temp - 250)) || temp=$((temp + 250))
        [ "$temp" -lt 2500 ] && temp=2500
        [ "$temp" -gt 6000 ] && temp=6000
        echo "$temp" > "$state"
        run
        notify-send -t 1500 'Night light' "${temp} K at night (lower is warmer)" ;;
    toggle)
        if pkill -x wlsunset; then
            notify-send -t 1500 'Night light' 'Off'
        else
            run
            notify-send -t 1500 'Night light' "On, ${temp} K at night"
        fi ;;
    *)
        echo "usage: $0 start|warmer|cooler|toggle" >&2; exit 1 ;;
esac
