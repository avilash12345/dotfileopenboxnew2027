#!/bin/bash
# tint2 executor: workspace indicator — active desktop as a filled dot,
# all other desktops as dimmed numbers.

cur=$(xprop -root _NET_CURRENT_DESKTOP 2>/dev/null | awk '{print $NF}')
[[ -z "$cur" ]] && cur=0
count=$(wmctrl -d 2>/dev/null | wc -l)
(( count < 1 )) && count=1

if [[ "$1" = "next" ]]; then
    next=$(( (cur + 1) % count ))
    xprop -root -f _NET_CURRENT_DESKTOP 32c -set _NET_CURRENT_DESKTOP "$next" >/dev/null 2>&1
    exit 0
fi

dot=$(printf '\uf192')   # fa dot-circle

printf '<span foreground="#ffffff">%s</span>' "$dot"
for (( i = 0; i < count; i++ )); do
    if (( i == cur )); then
        printf ' <span foreground="#ffffff"><b>%d</b></span>' "$i"
    else
        printf ' <span foreground="#a6adc8">%d</span>' "$i"
    fi
done
