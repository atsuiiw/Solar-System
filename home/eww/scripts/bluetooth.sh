#!/usr/bin/env bash
# Bluetooth state for the eww connectivity panel: {"on":bool,"connected":int}
on=false
bluetoothctl show 2>/dev/null | grep -q 'Powered: yes' && on=true
connected=$(bluetoothctl devices Connected 2>/dev/null | grep -c '^Device')
jq -cn --argjson on "$on" --argjson connected "${connected:-0}" '{on: $on, connected: $connected}'
