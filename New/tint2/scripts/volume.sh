#!/bin/bash
# tint2 executor: volume level + control (PipeWire/PulseAudio)
# Usage: volume.sh [up|down|toggle]

STEP=5
wp_sink="@DEFAULT_AUDIO_SINK@"
pa_sink="@DEFAULT_SINK@"

have() { command -v "$1" >/dev/null 2>&1; }

get_muted() {
    if have wpctl; then
        wpctl get-volume "$wp_sink" 2>/dev/null | grep -q MUTED
    elif have pamixer; then
        [ "$(pamixer --get-mute 2>/dev/null)" = "true" ]
    elif have pactl; then
        pactl get-sink-mute "$pa_sink" 2>/dev/null | grep -qi yes
    else
        return 1
    fi
}

get_vol() {
    if have wpctl; then
        wpctl get-volume "$wp_sink" 2>/dev/null | awk '{printf "%d", $2 * 100}'
    elif have pamixer; then
        pamixer --get-volume 2>/dev/null
    elif have pactl; then
        pactl get-sink-volume "$pa_sink" 2>/dev/null | grep -oP '\d+%' | head -1 | tr -d '%'
    fi
}

set_vol() {
    local delta=$1
    if have wpctl; then
        wpctl set-volume "$wp_sink" "${STEP}%${delta}"
    elif have pamixer; then
        if [ "$delta" = "+" ]; then
            pamixer -i "$STEP"
        else
            pamixer -d "$STEP"
        fi
    elif have pactl; then
        pactl set-sink-volume "$pa_sink" "${delta}${STEP}%"
    fi
}

case "$1" in
    up)     set_vol "+" ;;
    down)   set_vol "-" ;;
    toggle)
        if have wpctl; then
            wpctl set-mute "$wp_sink" toggle
        elif have pamixer; then
            pamixer -t
        elif have pactl; then
            pactl set-sink-mute "$pa_sink" toggle
        fi
        exit 0
        ;;
esac

if get_muted; then
    printf '\uf6a9  Muted'
    exit 0
fi

vol=$(get_vol)
vol=${vol:-0}

if   (( vol >= 50 )); then icon='\uf028'
elif (( vol > 0 ));   then icon='\uf027'
else                       icon='\uf026'
fi

printf '%b  %s%%' "$icon" "$vol"
