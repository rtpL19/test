#!/bin/bash

music=(
  ${bracket_defaults[@]}
  background.image.corner_radius=4
  background.image.padding_left=2
  background.image.scale=0.01
  background.color=0x55ff4d8d
  label.color=0xffff4d8d
  label.max_chars=24
  label.padding_left=$PADDINGS
  label.padding_right=$PADDINGS
  label.scroll_duration=100
  background.padding_left=20
  padding_right=$PADDINGS
  script="$PLUGIN_DIR/music.sh"
  click_script="$PLUGIN_DIR/music.sh"
  updates=on
  update_freq=5
)

sketchybar \
  --add item music $1 \
  --set music "${music[@]}" \
  --subscribe music mouse.clicked