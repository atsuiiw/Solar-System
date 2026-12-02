#!/usr/bin/env bash
set -euo pipefail

wallpaper_dir="$HOME/Pictures/wallpapers"
mapfile -t wallpapers < <(find "$wallpaper_dir" -maxdepth 1 -type f \( -iname '*.png' -o -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.webp' -o -iname '*.bmp' \) | sort)

[ ${#wallpapers[@]} -eq 0 ] && exit 1

current=$(hyprctl hyprpaper listactive 2>/dev/null | awk -F': ' '/^HDMI-A-1:/ {print $2}') || true

next_index=0
for i in "${!wallpapers[@]}"; do
    if [ "${wallpapers[$i]}" = "$current" ]; then
        next_index=$(( (i + 1) % ${#wallpapers[@]} ))
        break
    fi
done

wallpaper="${wallpapers[$next_index]}"
hyprctl hyprpaper wallpaper "HDMI-A-1, $wallpaper, cover"
