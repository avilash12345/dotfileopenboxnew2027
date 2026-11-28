#!/bin/bash
# tint2 executor: CPU label + live tooltip (stderr is used as the tooltip).

out=$(/home/avilash/.config/tint2/scripts/cpu.sh)
printf '%s' "$out"
printf 'CPU usage: %s' "$out" >&2
