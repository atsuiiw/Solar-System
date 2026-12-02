#!/usr/bin/env bash
# Weather for the hyprlock weather tile, from wttr.in (located by your IP).
# Cached for 30 minutes so the lock screen doesn't hit the network constantly.
#   weather.sh --weather   ->  "⛅ +7°C"
#   weather.sh --location  ->  "Ludhiana"

cache="$HOME/.cache/hyprlock/weather"
mkdir -p "$(dirname "$cache")"

if [ ! -s "$cache" ] || [ $(( $(date +%s) - $(stat -c %Y "$cache") )) -gt 1800 ]; then
    data=$(curl -sf --max-time 5 'https://wttr.in/?format=%c|%t|%C|%l')
    # wttr.in answers errors with plain text, so only keep well-formed replies.
    if [[ "$data" == *"|"*"|"*"|"* ]]; then
        echo "$data" > "$cache"
    fi
fi

IFS='|' read -r icon temp cond loc < "$cache" 2>/dev/null

case "$1" in
    --weather)
        if [ -n "$temp" ]; then echo "${icon// /} ${temp#+}"; else echo "󰖪 offline"; fi
        ;;
    --condition) echo "${cond:0:16}" ;;
    --location)
        loc=${loc%%,*}       # "Ludhiana, Punjab, India" -> "Ludhiana"
        echo "${loc^}"
        ;;
    *) echo "usage: $0 --weather|--condition|--location" >&2; exit 1 ;;
esac
