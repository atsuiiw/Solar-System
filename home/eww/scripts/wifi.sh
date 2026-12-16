#!/usr/bin/env bash
# Wi-Fi state for the eww connectivity panel: {"on":bool,"ssid":"..."}
state=$(nmcli -t -f WIFI general 2>/dev/null)
ssid=$(nmcli -t -f active,ssid device wifi list --rescan no 2>/dev/null | sed -n 's/^yes://p' | head -n1)
on=false
[ "$state" = enabled ] && on=true
jq -cn --argjson on "$on" --arg ssid "$ssid" '{on: $on, ssid: $ssid}'
