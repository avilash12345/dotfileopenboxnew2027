#!/bin/bash
# tint2 executor: right-hand status pill — volume, wifi, temperature,
# battery and clock, with Pango markup for per-icon colors.

vol_icon=$(printf '\uf028')    # speaker
wifi_icon=$(printf '\uf1eb')   # wifi
temp_icon=$(printf '\uf2c8')   # thermometer
bat_icon=$(printf '\uf240')    # battery-full

# --- volume (PipeWire first) ---
vol=0
if command -v wpctl >/dev/null 2>&1; then
    vol=$(wpctl get-volume @DEFAULT_AUDIO_SINK@ 2>/dev/null | awk '{printf "%d", $2 * 100}')
elif command -v pamixer >/dev/null 2>&1; then
    vol=$(pamixer --get-volume 2>/dev/null)
fi
[[ -z "$vol" ]] && vol=0

# --- wifi signal percentage ---
wifi='--'
iface=$(iw dev 2>/dev/null | awk '/Interface/{print $2; exit}')
if [[ -n "$iface" ]]; then
    dbm=$(iw dev "$iface" link 2>/dev/null | awk '/signal:/{print $2; exit}')
    if [[ -n "$dbm" ]]; then
        wifi=$(awk -v d="$dbm" 'BEGIN { p = 2 * (d + 100); if (p < 0) p = 0; if (p > 100) p = 100; printf "%d", p }')
    fi
fi

# --- CPU temperature ---
temp='--'
if [[ -r /sys/class/thermal/thermal_zone0/temp ]]; then
    temp=$(awk '{printf "%d", $1 / 1000}' /sys/class/thermal/thermal_zone0/temp)
fi

# --- battery (only on laptops) ---
battery=''
for f in /sys/class/power_supply/BAT*/capacity; do
    [[ -r "$f" ]] || continue
    pct=$(tr -dc '0-9' < "$f")
    [[ -n "$pct" ]] && battery="  <span foreground=\"#a6e3a1\">$bat_icon</span> ${pct}%"
    break
done
[[ -z "$battery" ]] && battery="  <span foreground=\"#a6e3a1\">$bat_icon</span> AC"

printf '<span foreground="#f38ba8">%s</span> %s%%' "$vol_icon" "$vol"
printf '  <span foreground="#f9e2af">%s</span> %s%%' "$wifi_icon" "$wifi"
printf '  <span foreground="#89dceb">%s</span> %s°C' "$temp_icon" "$temp"
printf '%s' "$battery"
