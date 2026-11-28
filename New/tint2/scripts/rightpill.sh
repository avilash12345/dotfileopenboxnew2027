#!/bin/bash
# tint2 executor: volume / battery / disk / CPU / RAM / brightness in one pill.
# Stdout = panel text (Pango markup); stderr = live tooltip.

vol_icon=$(printf '\uf028')
bat_icon=$(printf '\uf240')
disk_icon=$(printf '\uf0a0')
cpu_icon=$(printf '\uf233')
ram_icon=$(printf '\uf2db')
bri_icon=$(printf '\uf185')

# --- volume ---
vol=0
if command -v wpctl >/dev/null 2>&1; then
    vol=$(wpctl get-volume @DEFAULT_AUDIO_SINK@ 2>/dev/null | awk '{printf "%d", $2 * 100}')
elif command -v pamixer >/dev/null 2>&1; then
    vol=$(pamixer --get-volume 2>/dev/null)
fi
[[ -z "$vol" ]] && vol=0

# --- battery ---
battery=''
for f in /sys/class/power_supply/BAT*/capacity; do
    [[ -r "$f" ]] || continue
    pct=$(tr -dc '0-9' < "$f")
    [[ -n "$pct" ]] && battery="  <span foreground=\"#a6e3a1\">$bat_icon</span> ${pct}%"
    break
done
[[ -z "$battery" ]] && battery="  <span foreground=\"#a6e3a1\">$bat_icon</span> AC"

# --- disk ---
disk=$(df --output=pcent / 2>/dev/null | awk 'NR==2 { gsub(/[ %]/, ""); print }')
[[ -z "$disk" ]] && disk='?'

# --- cpu / ram (reuse the existing counters) ---
cpu=$(/home/avilash/.config/tint2/scripts/cpu.sh 2>/dev/null | awk '{print $NF}')
ram=$(/home/avilash/.config/tint2/scripts/mem.sh 2>/dev/null | awk '{print $NF}')
[[ -z "$cpu" ]] && cpu='?'
[[ -z "$ram" ]] && ram='?'

# --- brightness ---
bri=$(/home/avilash/.config/tint2/scripts/brightness.sh)

printf '<span foreground="#f38ba8">%s</span> %s%%' "$vol_icon" "$vol"
printf '%s' "$battery"
printf '  <span foreground="#f9e2af">%s</span> %s%%' "$disk_icon" "$disk"
printf '  <span foreground="#89b4fa">%s</span> %s' "$cpu_icon" "$cpu"
printf '  <span foreground="#cba6f7">%s</span> %s' "$ram_icon" "$ram"
printf '  <span foreground="#89dceb">%s</span> %s%%' "$bri_icon" "$bri"

printf 'CPU: %s  RAM: %s  Disk: %s%%  Volume: %s%%  Brightness: %s%%' \
    "$cpu" "$ram" "$disk" "$vol" "$bri" >&2
