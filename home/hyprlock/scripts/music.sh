#!/usr/bin/env bash
# Now-playing info for the hyprlock music card. Works with any MPRIS player
# (Spotify, Firefox, mpv, ...): playerctl picks the active one.
#   music.sh --source | --title | --artist | --status | --art

cover_dir="$HOME/.cache/hyprlock"
cover="$cover_dir/cover.png"

meta() { playerctl metadata --format "{{ $1 }}" 2>/dev/null; }

# Shorten to N characters, adding "..." if cut.
trim() {
    local s=$1 n=$2
    if [ "${#s}" -gt "$n" ]; then echo "${s:0:n}..."; else echo "$s"; fi
}

# Download (or copy) the album art and print its path, for the image widget's
# reload_cmd. Only re-fetches when the track's art URL changes.
art() {
    mkdir -p "$cover_dir"
    local url
    url=$(meta "mpris:artUrl")
    if [ -z "$url" ]; then
        rm -f "$cover" "$cover_dir/cover.url"
        return
    fi
    if [ "$url" != "$(cat "$cover_dir/cover.url" 2>/dev/null)" ]; then
        local tmp="$cover_dir/cover.download"
        case "$url" in
            file://*) cp "${url#file://}" "$tmp" 2>/dev/null ;;
            *) curl -sfL --max-time 5 -o "$tmp" "$url" ;;
        esac
        # Hyprlock picks the decoder from the extension, so always make a PNG.
        magick "$tmp" "$cover" 2>/dev/null && echo "$url" > "$cover_dir/cover.url"
        rm -f "$tmp"
    fi
    [ -f "$cover" ] && echo "$cover"
}

case "$1" in
    --source)
        player=$(playerctl metadata --format '{{ playerName }}' 2>/dev/null)
        if [ -n "$player" ]; then echo "${player^}  󰎆"; else echo "Nothing playing"; fi
        ;;
    --title)  trim "$(meta xesam:title)" 18 ;;
    --artist) trim "$(meta xesam:artist)" 24 ;;
    --status)
        case "$(playerctl status 2>/dev/null)" in
            Playing) echo "󰏤" ;;
            Paused)  echo "󰐊" ;;
            *)       echo "" ;;
        esac
        ;;
    --art) art ;;
    *) echo "usage: $0 --source|--title|--artist|--status|--art" >&2; exit 1 ;;
esac
