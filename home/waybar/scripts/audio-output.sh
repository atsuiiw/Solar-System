#!/usr/bin/env bash
# Pick the default audio output (sink) with rofi. Used by the waybar
# pulseaudio module's on-click.
set -euo pipefail

# Close the menu if it's already open (second click on the module).
if pgrep -x rofi >/dev/null; then
    pkill -x rofi
    exit 0
fi

dump=$(pw-dump)

default=$(jq -r '
    .[] | select(.type == "PipeWire:Interface:Metadata" and .props["metadata.name"] == "default")
    | .metadata[] | select(.key == "default.audio.sink") | .value.name
' <<<"$dump")

# One line per sink: "<id>\t<description>", current default marked with ●
mapfile -t sinks < <(jq -r --arg def "$default" '
    .[] | select(.type == "PipeWire:Interface:Node" and .info.props["media.class"] == "Audio/Sink")
    | .info.props as $p
    | "\(.id)\t\(if $p["node.name"] == $def then "● " else "   " end)\($p["node.description"] // $p["node.nick"] // $p["node.name"])"
' <<<"$dump")

[ ${#sinks[@]} -eq 0 ] && exit 1

# Show only the descriptions; rofi returns the index of the chosen line.
choice=$(printf '%s\n' "${sinks[@]}" | cut -f2 |
    rofi -dmenu -i -p "Output" -format i -no-custom \
        -theme-str 'entry { placeholder: "Audio output..."; }') || exit 0

id=$(cut -f1 <<<"${sinks[$choice]}")
wpctl set-default "$id"
