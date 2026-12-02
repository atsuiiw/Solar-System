#!/usr/bin/env bash
set -euo pipefail

read -r total used <<< "$(free -m | awk '/^Mem:/ {print $2, $3}')"
percent=$(( used * 100 / total ))

class="normal"
if [ "$percent" -ge 90 ]; then
    class="critical"
elif [ "$percent" -ge 75 ]; then
    class="warning"
fi

jq -nc --arg text "${percent}%" --arg tooltip "${used}MB / ${total}MB" --arg class "$class" \
    '{text: $text, tooltip: $tooltip, class: $class}'
