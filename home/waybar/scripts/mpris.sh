#!/usr/bin/env bash
set -uo pipefail

mapfile -t players < <(playerctl -a metadata --format '{{status}}|{{artist}}|{{title}}' 2>/dev/null)

chosen=""
for line in "${players[@]}"; do
    [[ "$line" == Playing\|* ]] && chosen="$line" && break
done
if [ -z "$chosen" ]; then
    for line in "${players[@]}"; do
        [[ "$line" == Paused\|* ]] && chosen="$line" && break
    done
fi

if [ -z "$chosen" ]; then
    echo '{"text": "", "class": "stopped"}'
    exit 0
fi

IFS='|' read -r status artist title <<< "$chosen"
text="${artist:+$artist - }${title}"

case "$status" in
    Playing) icon="" ;;
    Paused)  icon="" ;;
esac

jq -nc --arg text "$icon $text" --arg tooltip "$text" --arg class "${status,,}" \
    '{text: $text, tooltip: $tooltip, class: $class}'
