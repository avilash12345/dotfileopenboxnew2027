#!/bin/bash
# tint2 executor: memory label + live tooltip (stderr is used as the tooltip).

out=$(/home/avilash/.config/tint2/scripts/mem.sh)
printf '%s' "$out"
printf 'Memory usage: %s' "$out" >&2
