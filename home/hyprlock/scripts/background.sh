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
# when the wallpaper or this script changes. lock.sh runs it before locking.
#
# If you move the pills or the card in hyprlock.conf, update the rectangles
# below (screen pixels on 2560x1440, from the top-left corner).

set -euo pipefail

wall=/home/atsuiiw/Pictures/wallpapers/wallhaven-qzv6rd.jpg
width=2560
height=1440

edge_blur=30   # blur strength at the left edge (fades to 0 at the centre)
glass_blur=25  # extra blur behind the widgets

# Widget rectangles: x1,y1 x2,y2 corner-radius
user_box="226,936 653,1009 36,36"    # username pill: 427x73 at (-840, -253)
input_box="226,1025 653,1098 36,36"  # password box:  427x73 at (-840, -342)
card_box="206,1128 673,1275 27,27"   # music card:    467x147 at (-840, -482)

out_dir="$HOME/.cache/hyprlock"
out="$out_dir/background.png"
stamp="$out_dir/background.stamp"
mkdir -p "$out_dir"

# Rebuild only when the wallpaper, its timestamp, or this script changed.
want="$wall|$(stat -c %Y "$wall")|$(md5sum < "$0")"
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
