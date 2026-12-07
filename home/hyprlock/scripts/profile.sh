#!/usr/bin/env bash
# Prints which hyprlock layout fits the focused monitor: "1440p" or "1080p".
# lock.sh uses it to pick the config, background.sh to size the background.
#
#   1440p -> ~/.config/hypr/hyprlock.conf        (venus, 2560x1440)
#   1080p -> ~/.config/hypr/hyprlock-1080p.conf  (neptune, 1920x1080)

# Logical height = pixel height / scale (hyprlock positions are logical pixels).
height=$(hyprctl monitors -j 2>/dev/null |
    jq -r '[.[] | select(.focused)][0] // .[0] | (.height / .scale) | floor' 2>/dev/null)

if [ -n "$height" ] && [ "$height" -le 1200 ]; then
    echo 1080p
else
    echo 1440p
fi
