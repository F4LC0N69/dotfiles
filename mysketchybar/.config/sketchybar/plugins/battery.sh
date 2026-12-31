#!/usr/bin/env zsh
PERCENTAGE="$(pmset -g batt | grep -Eo "\d+%" | cut -d% -f1)"
CHARGING="$(pmset -g batt | grep 'AC Power')"

if [ -z "$PERCENTAGE" ]; then
  exit 0
fi

case "${PERCENTAGE}" in
  9[0-9]|100) ICON="󰁹" ;;
  [6-8][0-9]) ICON="󰂀" ;;
  [3-5][0-9]) ICON="󰁾" ;;
  [1-2][0-9]) ICON="󰁻" ;;
  *)          ICON="󰂎" ;;
esac

COLOR="0xffa6e3a1" # Green
if [ -n "$CHARGING" ]; then
  ICON="󰂄"
  COLOR="0xfff9e2af" # Yellow
elif [ "$PERCENTAGE" -le 20 ]; then
  COLOR="0xfff38ba8" # Red
fi

sketchybar --set "$NAME" icon="$ICON" icon.color="$COLOR" label="${PERCENTAGE}%"
