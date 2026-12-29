#!/usr/bin/env bash
ASSET_DIR="$HOME/.config/sketchybar/assets/bongocat"
STATE_FILE="/tmp/bongocat_state"

draw_next(){
state=$(cat "$STATE_FILE" 2>/dev/null || echo 0)
next=$(( (state + 1) % 3 ))
echo "$next" > "$STATE_FILE"

case "$next" in
  0) img="$ASSET_DIR/cat-rest.png" ;;
  1) img="$ASSET_DIR/cat-left.png" ;;
  2) img="$ASSET_DIR/cat-right.png" ;;
esac

sketchybar --set "$NAME" background.image="$img"
}

draw_next
sleep 0.5
draw_next
