# Function menu (Super+F): a small rofi list. Styled by rofi/config.rasi, so it
# follows the switch-theme colours.

menu() { # menu <prompt> <rows>, reads options on stdin
    rofi -dmenu -i -no-custom -p "$1" \
        -theme-str "window { width: 280px; } listview { lines: $2; }"
}

choice=$(printf '%s\n' \
    "󰸉  Next Wallpaper" \
    "󰜉  Restart Waybar" \
    "★  Themes" \
    | menu Functions 3) || exit 0 # Escape


case "$choice" in
    *"Next Wallpaper") exec "$HOME/.config/waybar/scripts/next-wallpaper.sh" ;;
    *"Restart Waybar") exec systemctl --user restart waybar ;;
    *"Themes") exec switch-theme ;;
esac
