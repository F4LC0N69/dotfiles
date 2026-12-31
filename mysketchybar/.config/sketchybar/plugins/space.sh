#!/usr/bin/env zsh

if [ "$SELECTED" = "true" ]; then
  sketchybar --set "$NAME" \
    icon.color="0xff1e1e2e" \
    background.color="0xffcba6f7"
else
  sketchybar --set "$NAME" \
    icon.color="0xffa6adc8" \
    background.color="0x00000000"
fi
