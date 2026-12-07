#!/usr/bin/env bash
# Lock the screen: build the blurred background if needed, then start hyprlock
# with the layout that fits the focused monitor (see profile.sh).
# Used by Super+L, hypridle and the power menu (Super+M).

pidof hyprlock >/dev/null && exit 0

dir="$(dirname "$(readlink -f "$0")")"
profile=$("$dir/profile.sh")

case "$profile" in
    1080p) config="$HOME/.config/hypr/hyprlock-1080p.conf" ;;
    *)     config="$HOME/.config/hypr/hyprlock.conf" ;;
esac

# If the background can't be built, fall back to the plain wallpaper.
if ! "$dir/background.sh"; then
    mkdir -p "$HOME/.cache/hyprlock"
    wall=$("$dir/background.sh" --wallpaper)
    [ -n "$wall" ] && ln -sf "$wall" "$HOME/.cache/hyprlock/background.png"
fi

exec hyprlock -c "$config" "$@"
