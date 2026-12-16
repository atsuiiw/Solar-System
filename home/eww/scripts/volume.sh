#!/usr/bin/env bash
# Default output/input volume for the eww connectivity panel:
#   volume.sh sink|source  ->  {"volume":int,"muted":bool}
case "${1:-sink}" in
    sink)   target=@DEFAULT_AUDIO_SINK@ ;;
    source) target=@DEFAULT_AUDIO_SOURCE@ ;;
    *) echo "usage: $0 [sink|source]" >&2; exit 2 ;;
esac
out=$(wpctl get-volume "$target" 2>/dev/null) # e.g. "Volume: 0.65 [MUTED]"
volume=$(awk '{ printf "%d", $2 * 100 + 0.5 }' <<<"$out")
muted=false
[[ $out == *MUTED* ]] && muted=true
jq -cn --argjson volume "${volume:-0}" --argjson muted "$muted" '{volume: $volume, muted: $muted}'
