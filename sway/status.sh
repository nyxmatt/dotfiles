#!/bin/sh
# Bottom bar for swaybar (replaces i3status).
# Shows: Bluetooth (only when on) | Wi-Fi | RAM | mic | brightness | volume | battery | time
# Refreshes every second; Wi-Fi and Bluetooth every 5 s. Click MIC to toggle it.
# The volume, mic and brightness keys refresh it at once with:

#   kill -USR1 "$(cat $XDG_RUNTIME_DIR/sway-status.pid)"

bat=/sys/class/power_supply/BAT0

json() { printf '%s' "$1" | sed 's/\\/\\\\/g; s/"/\\"/g'; }

block() { # name text [colour]
    out="$out{\"name\":\"$1\",\"full_text\":\"$(json "$2")\"${3:+,\"color\":\"$3\"}},"
}

slow() {
    bt=
    if busctl get-property org.bluez /org/bluez/hci0 org.bluez.Adapter1 Powered 2>/dev/null |
       grep -q true; then
        bt='BT: on'
    fi
    # The access point in use: "*:SIGNAL:SSID" (colons in the SSID are escaped as \:)
    wifi=$(nmcli -t -f IN-USE,SIGNAL,SSID device wifi list --rescan no 2>/dev/null |
           sed -n 's/^\*:\([0-9]*\):\(.*\)$/\1 \2/p' | head -n 1 | sed 's/\\:/:/g')
    sig=${wifi%% *}
    ssid=${wifi#* }
    wdev=$(nmcli -t -f DEVICE,TYPE device 2>/dev/null | awk -F: '$2 == "wifi" { print $1; exit }')
    ip=$(ip -4 -o addr show dev "$wdev" 2>/dev/null | awk '{ sub(/\/.*/, "", $4); print $4; exit }')
}

trap 'kill "$sleep_pid" 2>/dev/null' USR1
echo $$ > "${XDG_RUNTIME_DIR:-/tmp}/sway-status.pid"

# Clicks on the MIC block toggle the microphone. Background jobs get
# /dev/null as stdin unless told otherwise, so pass swaybar's events on fd 3.
exec 3<&0
while read -r click; do
    case $click in
        *'"name":"mic"'*) pactl set-source-mute @DEFAULT_SOURCE@ toggle; kill -USR1 $$ ;;
    esac
done <&3 &

printf '{"version":1,"click_events":true}\n[\n'

last_slow=0
while :; do
    now=$(date +%s)
    if [ $((now - last_slow)) -ge 5 ]; then slow; last_slow=$now; fi
    out=
    [ -n "$bt" ] && block bt "$bt" '#729fcf'

    rx=$(cat "/sys/class/net/$wdev/statistics/rx_bytes" 2>/dev/null)
    speed=0
    [ -n "$rx" ] && [ -n "$prev_rx" ] && speed=$(( (rx - prev_rx) / 1024 ))
    prev_rx=$rx
    [ "$speed" -lt 0 ] && speed=0
    if [ "$speed" -ge 1024 ]; then spd="$((speed / 1024)) MiB/s"; else spd="$speed KiB/s"; fi

    if [ -n "$wifi" ]; then block wifi "W: Leaked IP: ${ip:-no IP} ($spd)" '#00cd00'
    else block wifi 'W: down' '#cd0000'; fi

    eth=enp1s0f0
    estate=$(cat /sys/class/net/$eth/operstate 2>/dev/null)
    eip=$(ip -4 -br addr show "$eth" 2>/dev/null | awk '{print $3}')
    eip=${eip%/*}
    espd=$(cat /sys/class/net/$eth/speed 2>/dev/null)
    espd="${espd:-?}Mb/s"

    if [ "$estate" = up ]; then block eth "E: Leaked IP: ${eip:-no IP} ($espd)" '#00cd00'
    else block eth 'E: down' '#cd0000'; fi

    block ram "$(awk '/^MemTotal/ { t = $2 } /^MemAvailable/ { a = $2 }
        END { printf "RAM: %.1f / %.1f GiB", (t - a) / 1048576, t / 1048576 }' /proc/meminfo)"

    block bri "BRI: $(brightnessctl -m 2>/dev/null | cut -d , -f 4)"

    vol=$(pactl get-sink-volume @DEFAULT_SINK@ 2>/dev/null | awk '{ print $5; exit }')
    if pactl get-sink-mute @DEFAULT_SINK@ 2>/dev/null | grep -q yes; then
        block vol "VOL: muted ($vol)" '#cd0000'
    elif [ "$vol" = 0% ]; then
        block vol 'VOL: 0%' '#cd0000'
    else
        block vol "VOL: $vol"
    fi

    if [ -r "$bat/capacity" ]; then
        cap=$(cat "$bat/capacity")
        case $(cat "$bat/status") in
            Charging) mark=' ⚡' ;; Full) mark=' full' ;; *) mark= ;;
        esac
                col=
        if [ -z "$mark" ]; then
            if [ "$cap" -lt 20 ]; then col='#cd0000'     # red: charge now
            elif [ "$cap" -lt 50 ]; then col='#cdcd00'    # yellow: mid
            fi
        fi
        block bat "BAT: $cap%$mark" "$col"
    fi

    block time "$(date '+%Y-%m-%d %H:%M:%S')"

    printf '[%s],\n' "${out%,}" || exit 0
    sleep "$(awk -v n="$(date +%N)" 'BEGIN { printf "%.3f", (1010000000 - n) / 1000000000 }')" &
    sleep_pid=$!
    wait "$sleep_pid"
    # sleep 1 & sleep_pid=$!; wait "$sleep_pid"
done
