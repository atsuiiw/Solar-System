#!/usr/bin/env bash
# Usage:
#   tailscale-toggle.sh status   -> waybar JSON (text/tooltip/class)
#   tailscale-toggle.sh          -> toggle tailscale up/down
set -uo pipefail

json=$(tailscale status --json 2>/dev/null || true)
state=$(jq -r '.BackendState // "Stopped"' <<<"$json" 2>/dev/null || echo "Stopped")
[ -z "$state" ] && state="Stopped"

if [ "${1:-}" = "status" ]; then
    if [ "$state" = "Running" ]; then
        ip=$(jq -r '.Self.TailscaleIPs[0] // "?"' <<<"$json")
        host=$(jq -r '.Self.HostName // "?"' <<<"$json")
        tailnet=$(jq -r '.CurrentTailnet.Name // .MagicDNSSuffix // "?"' <<<"$json")
        online=$(jq '[.Peer // {} | .[] | select(.Online)] | length' <<<"$json")
        exit_node=$(jq -r '[.Peer // {} | .[] | select(.ExitNode) | .HostName][0] // "none"' <<<"$json")
        tooltip="Tailscale: connected\nHost: $host ($ip)\nTailnet: $tailnet\nPeers online: $online\nExit node: $exit_node\n\nClick to disconnect"
        printf '{"text":"󰖂","tooltip":"%s","class":"connected","alt":"connected"}\n' "$tooltip"
    else
        tooltip="Tailscale: $state\n\nClick to connect"
        printf '{"text":"󰖂","tooltip":"%s","class":"disconnected","alt":"disconnected"}\n' "$tooltip"
    fi
    exit 0
fi

if [ "$state" = "Running" ]; then
    action=down
else
    action=up
fi

# Works without root if this user is the tailscale operator
# (tailscale set --operator=$USER); otherwise ask for sudo in a terminal.
if ! tailscale "$action" 2>/dev/null; then
    kitty --hold sudo tailscale "$action"
fi

# Refresh the waybar module immediately.
pkill -RTMIN+8 waybar || true
