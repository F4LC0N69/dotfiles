#!/usr/bin/env zsh

CORES="$(sysctl -n hw.ncpu)"

# Sum per-CPU user + sys ticks from `top` (1 sample) and normalize to 0.00 - 1.00
NORM="$(top -l 1 -n 0 | awk -v c="$CORES" '
  /CPU usage:/ {
    gsub(/%/, "", $3); gsub(/%/, "", $5)
    total = ($3 + $5) / 100
    if (total > 1) total = 1
    if (total < 0) total = 0
    printf "%.2f", total
    exit
  }
')"

[ -z "$NORM" ] && NORM="0.00"

COLOR="$(awk -v v="$NORM" 'BEGIN {
  if (v >= 0.80)      print "0xfff38ba8" # Red
  else if (v >= 0.50) print "0xfff9e2af" # Yellow
  else                print "0xffa6e3a1" # Green
}')"

sketchybar --set "$NAME" icon="󰻠" icon.color="$COLOR" label="$NORM"
