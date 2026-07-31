#!/bin/bash

# Source icon mapping function
source "$CONFIG_DIR/plugins/icon_map_fn.sh"

# Fetch apps running in this specific workspace ($1 is passed from sketchybarrc)
apps=$(aerospace list-windows --workspace "$1" --format "%{app-name}" 2>/dev/null)

icon_strip=""
if [ -n "$apps" ]; then
    while IFS= read -r app; do
        icon_map "$app"
        icon_strip+="$icon_result "
    done <<< "$apps"
fi

if [ -n "$icon_strip" ]; then
    sketchybar --set "$NAME"\
        icon.padding_right=4 \
        label.padding_left=4    
else
    sketchybar --set "$NAME"\
        icon.padding_right=0 \
        label.padding_left=0
fi

# Update colors, workspace background highlight, and app icon strip
if [ "$1" = "$FOCUSED_WORKSPACE" ]; then
    sketchybar --set "$NAME" \
        icon.color=0xe08839ef \
        label.color=0xe08839ef \
        background.color=0xaa3b2d54 \
        background.drawing=on \
        label="$icon_strip"
else
    sketchybar --set "$NAME" \
        icon.color=0xffffffff \
        label.color=0xffffffff \
        background.color=0xaa3b2d54 \
        background.drawing=off \
        label="$icon_strip"
fi