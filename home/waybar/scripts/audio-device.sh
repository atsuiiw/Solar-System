#!/usr/bin/env bash
# Pick the default audio output or input with rofi. Used by the waybar
# pulseaudio modules' on-click.
#   audio-device.sh sink    -> outputs (speakers, headphones)
#   audio-device.sh source  -> inputs (microphones)
set -euo pipefail

case "${1:-sink}" in
    sink)   class="Audio/Sink";   key="default.audio.sink";   prompt="Output" ;;
    source) class="Audio/Source"; key="default.audio.source"; prompt="Input" ;;
    *) echo "usage: $0 [sink|source]" >&2; exit 2 ;;
esac

# Close the menu if it's already open (second click on the module).
if pgrep -x rofi >/dev/null; then
    pkill -x rofi
    exit 0
fi

dump=$(pw-dump)

default=$(jq -r --arg key "$key" '
    .[] | select(.type == "PipeWire:Interface:Metadata" and .props["metadata.name"] == "default")
    | .metadata[] | select(.key == $key) | .value.name
' <<<"$dump")

# One line per device: "<id>\t<description>", current default marked with ●
mapfile -t devices < <(jq -r --arg def "$default" --arg class "$class" '
    .[] | select(.type == "PipeWire:Interface:Node" and .info.props["media.class"] == $class)
    | .info.props as $p
    | "\(.id)\t\(if $p["node.name"] == $def then "● " else "   " end)\($p["node.description"] // $p["node.nick"] // $p["node.name"])"
' <<<"$dump")

[ ${#devices[@]} -eq 0 ] && exit 1

# Show only the descriptions; rofi returns the index of the chosen line.
choice=$(printf '%s\n' "${devices[@]}" | cut -f2 |
    rofi -dmenu -i -p "$prompt" -format i -no-custom \
        -theme-str "entry { placeholder: \"Audio ${prompt,,}...\"; }") || exit 0

id=$(cut -f1 <<<"${devices[$choice]}")
wpctl set-default "$id"
