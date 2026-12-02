#!/usr/bin/env bash
# Lock the screen: build the blurred background if needed, then start hyprlock.
# Used by Super+L, hypridle and the wlogout "Lock" button.

pidof hyprlock >/dev/null && exit 0

dir="$(dirname "$(readlink -f "$0")")"
# If the background can't be built, fall back to the plain wallpaper.
if ! "$dir/background.sh"; then
    mkdir -p "$HOME/.cache/hyprlock"
    ln -sf /home/atsuiiw/Pictures/wallpapers/wallhaven-xe7w23.jpg "$HOME/.cache/hyprlock/background.png"
fi

exec hyprlock "$@"
