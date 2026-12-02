#!/usr/bin/env bash
# Text for the red hyprlock tile: battery percentage on a laptop, memory usage
# on a desktop (no battery).

bat=$(ls -d /sys/class/power_supply/BAT* 2>/dev/null | head -n1)

if [ -n "$bat" ]; then
    pct=$(cat "$bat/capacity")
    if [ "$(cat "$bat/status")" = "Charging" ]; then icon="󰂄"; else icon="󰁹"; fi
    echo "$icon $pct%"
else
    used=$(awk '/MemTotal/ {t=$2} /MemAvailable/ {a=$2} END {printf "%d", (t-a)*100/t}' /proc/meminfo)
    echo "󰍛 $used%"
fi
