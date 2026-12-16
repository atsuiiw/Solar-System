# Switch the waybar/swaync/rofi colour theme.
#   switch-theme          pick from a rofi menu
#   switch-theme next     cycle to the next theme
#   switch-theme <name>   switch to <name>

theme_dir="${XDG_CONFIG_HOME:-$HOME/.config}/theme"

mapfile -t themes < <(find "$theme_dir/themes" -mindepth 1 -maxdepth 1 -type d -printf '%f\n' | sort)
[ ${#themes[@]} -eq 0 ] && { echo "no themes in $theme_dir/themes" >&2; exit 1; }

current=$(basename "$(readlink "$theme_dir/current" 2>/dev/null || true)")
current_index=0
for i in "${!themes[@]}"; do
    [ "${themes[$i]}" = "$current" ] && current_index=$i
done

case "${1:-}" in
    "")
        choice=$(printf '%s\n' "${themes[@]}" \
            | rofi -dmenu -i -p Theme -selected-row "$current_index") || exit 0
        ;;
    next)
        choice=${themes[$(( (current_index + 1) % ${#themes[@]} ))]}
        ;;
    *)
        choice=$1
        ;;
esac

if [ ! -d "$theme_dir/themes/$choice" ]; then
    echo "unknown theme: $choice (have: ${themes[*]})" >&2
    exit 1
fi

# Swap the symlink atomically so apps never see it missing.
ln -sfn "themes/$choice" "$theme_dir/current.tmp"
mv -Tf "$theme_dir/current.tmp" "$theme_dir/current"

# rofi reads its style at launch, so only these need a nudge.
systemctl --user reload waybar 2>/dev/null || true
swaync-client -rs >/dev/null 2>&1 || true

# eww compiles its SCSS (which imports the palette) at load; only if running.
if command -v eww >/dev/null && eww ping >/dev/null 2>&1; then
    eww reload >/dev/null 2>&1 || true
fi
