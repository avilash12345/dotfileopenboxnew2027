#!/bin/bash
# tint2 brightness helper — uses xrandr software dimming (no root needed).
# Usage: brightness.sh [up|down]   (no args = print current percentage)

STATE="/tmp/tint2_brightness.$USER"
OUTPUT=$(xrandr --query 2>/dev/null | awk '/ connected/ { print $1; exit }')
[[ -z "$OUTPUT" ]] && OUTPUT=$(xrandr 2>/dev/null | awk '/ connected/ { print $1; exit }')

get() {
    local pct
    pct=$(cat "$STATE" 2>/dev/null)
    [[ -z "$pct" ]] && pct=100
    printf '%s' "$pct"
}

step() {
    local pct delta=$1
    pct=$(get)
    pct=$((pct + delta))
    (( pct < 10 )) && pct=10
    (( pct > 100 )) && pct=100
    printf '%s\n' "$pct" > "$STATE"
    local level
    # 100% maps to the display's original 0.7 xrandr level
    level=$(awk -v p="$pct" 'BEGIN { printf "%.2f", 0.7 * p / 100 }')
    [[ -n "$OUTPUT" ]] && xrandr --output "$OUTPUT" --brightness "$level" >/dev/null 2>&1
}

case "$1" in
    up)   step 5 ;;
    down) step -5 ;;
    *)    get ;;
esac
