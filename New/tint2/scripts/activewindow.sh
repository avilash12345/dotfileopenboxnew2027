#!/bin/bash
# tint2 executor: title of the currently focused window

escape() { sed -e 's/&/\&amp;/g' -e 's/</\&lt;/g' -e 's/>/\&gt;/g'; }

wid=$(xprop -root _NET_ACTIVE_WINDOW 2>/dev/null | awk '{print $NF}')
if [[ -z "$wid" || "$wid" = "0x0" || "$wid" = "0x0000000" ]]; then
    printf 'Desktop'
    exit 0
fi

title=$(wmctrl -l 2>/dev/null | awk -v w="$wid" '
    tolower($1) == tolower(w) { for (i = 4; i <= NF; i++) printf "%s ", $i; exit }
')
title=${title%" "}

if [[ -z "$title" ]]; then
    title=$(xprop -id "$wid" WM_NAME _NET_WM_NAME 2>/dev/null |
        sed -n 's/^.* = "\([^"]*\)".*$/\1/p' | head -1)
fi

if [[ -z "$title" ]]; then
    printf 'Desktop'
else
    if (( ${#title} > 20 )); then
        title="${title:0:19}…"
    fi
    printf '%s' "$title" | escape
fi
