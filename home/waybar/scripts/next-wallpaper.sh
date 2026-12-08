#!/usr/bin/env bash
set -euo pipefail

wallpaper_dir="$HOME/Pictures/wallpapers"
mapfile -t wallpapers < <(find "$wallpaper_dir" -maxdepth 1 -type f \( -iname '*.png' -o -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.webp' -o -iname '*.bmp' \) | sort)

[ ${#wallpapers[@]} -eq 0 ] && exit 1

current=$(hyprctl hyprpaper listactive 2>/dev/null | awk -F': ' 'NR==1 {print $2}') || true

next_index=0
for i in "${!wallpapers[@]}"; do
    if [ "${wallpapers[$i]}" = "$current" ]; then
        next_index=$(( (i + 1) % ${#wallpapers[@]} ))
        break
    fi
done

wallpaper="${wallpapers[$next_index]}"

# Set it on each monitor by name: an empty monitor only changes the default,
# which monitors with their own block in hyprpaper.conf (e.g. HDMI-A-1) ignore.
mapfile -t monitors < <(hyprctl hyprpaper listactive 2>/dev/null | awk -F': ' 'NF>1 {print $1}' | sort -u)
if [ ${#monitors[@]} -eq 0 ]; then
    hyprctl hyprpaper wallpaper ", $wallpaper, cover"
else
    for m in "${monitors[@]}"; do
        hyprctl hyprpaper wallpaper "$m, $wallpaper, cover"
    done
fi
