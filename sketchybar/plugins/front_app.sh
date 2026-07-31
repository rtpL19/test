#!/bin/sh
source "$CONFIG_DIR/globalstyles.sh"

# Some events send additional information specific to the event in the $INFO
# variable. E.g. the front_app_switched event sends the name of the newly
# focused application in the $INFO variable:
# https://felixkratz.github.io/SketchyBar/config/events#events-and-scripting

if [ "$SENDER" = "front_app_switched" ]; then
  sketchybar --set $NAME \
    label="$INFO" \
    label.max_chars=10 \
    label.color=0xfff6c177 \
    icon.color=0xfff6c177 \
    icon.font="sketchybar-app-font:Regular:15" \
    background.padding_left=10 \
    icon="$($CONFIG_DIR/plugins/icon_map_fn.sh "$INFO")" \
    icon.padding_left=10 \
    label.padding_right=10 \
    background.color=0x33f6c177 \
    background.corner_radius=6 \
    background.height=24 \
    background.drawing=on
fi