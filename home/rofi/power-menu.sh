# Power menu (Super+M): a small rofi list. Styled by rofi/config.rasi, so it
# follows the switch-theme colours. Logout/reboot/shutdown ask first.

menu() { # menu <prompt> <rows>, reads options on stdin
    rofi -dmenu -i -no-custom -p "$1" \
        -theme-str "window { width: 280px; } listview { lines: $2; }"
}

confirm() {
    [ "$(printf 'No\nYes\n' | menu "$1?" 2)" = "Yes" ]
}

choice=$(printf '%s\n' \
    "󰌾  Lock" \
    "󰍃  Logout" \
    "󰤄  Suspend" \
    "󰒲  Hibernate" \
    "󰜉  Reboot" \
    "󰐥  Shutdown" \
    | menu Power 6) || exit 0 # Escape

case "$choice" in
    *Lock)      exec "$HOME/.config/hyprlock/scripts/lock.sh" ;;
    *Logout)    confirm "Log out" || exit 0; exec hyprctl dispatch 'hl.dsp.exit()' ;;
    *Suspend)   exec systemctl suspend ;;
    *Hibernate) exec systemctl hibernate ;;
    *Reboot)    confirm "Reboot" || exit 0; exec systemctl reboot ;;
    *Shutdown)  confirm "Shut down" || exit 0; exec systemctl poweroff ;;
esac
