#!/bin/bash
# Network state indicator for tint2: green = connected, red = disconnected.

icon=$(printf '\uf1eb')   # wifi glyph

connected=$(nmcli -t -f STATE device 2>/dev/null | grep -E 'connected' | grep -v 'disconnected' | head -1)

if [[ -n "$connected" ]]; then
    color='#a6e3a1'
else
    color='#f38ba8'
fi

printf '<span foreground="%s">%s</span>' "$color" "$icon"
