#!/usr/bin/env bash
# Builds the hyprlock background: the wallpaper with the blur baked in.
# Hyprlock itself can only blur the whole background evenly, so this script
# makes the effects with ImageMagick instead:
#
#   1. Gradient blur: fully blurred at the left edge, fading to sharp at the
#      centre of the screen.
#   2. Frosted glass: extra blur in the exact spots behind the username pill,
#      password box and music card.
#
# The result is cached in ~/.cache/hyprlock/background.png and only rebuilt
# when the wallpaper, the screen size or this script changes. lock.sh runs it
# before locking.
#
# The wallpaper is whatever hyprpaper shows on the focused monitor, so the lock
# screen matches the desktop. If that can't be found, the first image in
# ~/Pictures/wallpapers is used.
#   background.sh --wallpaper   prints the chosen wallpaper and exits
#
# If you move the pills or the card in hyprlock.conf / hyprlock-1080p.conf,
# update the rectangles below (screen pixels from the top-left corner).

set -euo pipefail

dir="$(dirname "$(readlink -f "$0")")"
wall_dir=$HOME/Pictures/wallpapers

# Current hyprpaper wallpaper: listactive prints "eDP-1: /path/to.jpg" per
# monitor. Prefer the focused monitor's line, else the first line.
focused=$(hyprctl monitors -j 2>/dev/null | jq -r '.[] | select(.focused) | .name' 2>/dev/null || true)
wall=$(hyprctl hyprpaper listactive 2>/dev/null |
    awk -F': ' -v m="$focused" 'NR == 1 {first = $2} $1 == m {mine = $2} END {print (mine != "" ? mine : first)}' || true)
if [ -z "$wall" ] || [ ! -f "$wall" ]; then
    wall=$(find "$wall_dir" -maxdepth 1 -type f \( -iname '*.png' -o -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.webp' \) 2>/dev/null | sort | head -n1)
fi

if [ "${1:-}" = "--wallpaper" ]; then
    echo "$wall"
    exit 0
fi
[ -n "$wall" ] || { echo "background.sh: no wallpaper found in $wall_dir" >&2; exit 1; }

edge_blur=30   # blur strength at the left edge (fades to 0 at the centre)
glass_blur=25  # extra blur behind the widgets

# Screen size and widget rectangles (x1,y1 x2,y2 corner-radius), per layout.
case "$("$dir/profile.sh")" in
    1080p)  # hyprlock-1080p.conf, column centre x = -630
        width=1920
        height=1080
        user_box="170,702 490,757 27,27"    # username pill: 320x55 at (-630, -190)
        input_box="170,769 490,825 27,27"   # password box:  320x55 at (-630, -257)
        card_box="155,847 505,957 20,20"    # music card:    350x110 at (-630, -362)
        ;;
    *)      # hyprlock.conf, column centre x = -840
        width=2560
        height=1440
        user_box="226,936 653,1009 36,36"   # username pill: 427x73 at (-840, -253)
        input_box="226,1025 653,1098 36,36" # password box:  427x73 at (-840, -342)
        card_box="206,1128 673,1275 27,27"  # music card:    467x147 at (-840, -482)
        ;;
esac

out_dir="$HOME/.cache/hyprlock"
out="$out_dir/background.png"
stamp="$out_dir/background.stamp"
mkdir -p "$out_dir"

# Rebuild only when the wallpaper, its timestamp, the size, or this script changed.
want="$wall|$(stat -c %Y "$wall")|${width}x${height}|$(md5sum < "$0")"
if [ -f "$out" ] && [ "$(cat "$stamp" 2>/dev/null)" = "$want" ]; then
    exit 0
fi

tmp="$out_dir/background.tmp.png"
half=$((width / 2))

# Each step makes a blurred copy, uses a mask as that copy's transparency
# (white = blurred shows, black = see-through), and lays it over the image.
magick "$wall" -resize "${width}x${height}^" -gravity center -extent "${width}x${height}" +repage +gravity \
    -write mpr:orig +delete \
    \
    `# 1. Gradient: white at the left edge fading to black at the centre` \
    \( -size "${height}x${half}" gradient:white-black -rotate -90 \
       -background black -gravity west -extent "${width}x${height}" +gravity +repage \
       -write mpr:edge_mask +delete \) \
    mpr:orig \
    \( mpr:orig -blur "0x$edge_blur" mpr:edge_mask -alpha off -compose CopyOpacity -composite \) \
    -compose over -composite \
    -write mpr:grad +delete \
    \
    `# 2. Frosted glass: white only inside the widget rectangles` \
    \( -size "${width}x${height}" xc:black -fill white \
       -draw "roundrectangle $user_box" \
       -draw "roundrectangle $input_box" \
       -draw "roundrectangle $card_box" \
       -write mpr:glass_mask +delete \) \
    mpr:grad \
    \( mpr:grad -blur "0x$glass_blur" mpr:glass_mask -alpha off -compose CopyOpacity -composite \) \
    -compose over -composite \
    "$tmp"

mv "$tmp" "$out"
echo "$want" > "$stamp"
