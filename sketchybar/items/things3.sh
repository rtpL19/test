#!/bin/bash

# Load global styles, colors and icon

POPUP_OFF='sketchybar --set things3 popup.drawing=off'

things3=(
  "${menu_defaults[@]}"
  label.color=0xff90a0ff
  background.color=0x557287fd
  label.max_chars=20
  label.padding_left=$PADDINGS
  label.padding_right=$PADDINGS
  background.padding_right=20
  popup.align=q
  script="$PLUGIN_DIR/things3.sh"
  click_script="sketchybar --set things3 popup.drawing=toggle"
  --subscribe things3 mouse.exited
                      mouse.exited.global
)

things3_refresh=(
  "${menu_item_defaults[@]}"
  icon=􀅈
  label="Refresh"
  click_script="$PLUGIN_DIR/things3.sh; $POPUP_OFF"
)

things3_show_today=(
  "${menu_item_defaults[@]}"
  icon=􀉉
  label="Open Things"
  click_script="open 'things:///show?id=today'; $POPUP_OFF"
)

# New item to complete the top task and immediately update sketchybar
things3_complete=(
  "${menu_item_defaults[@]}"
  icon=􀁢
  label="Complete Task"
  click_script="osascript -e 'tell application \"Things\" to set status of item 1 of to dos of list \"Today\" to completed'; $PLUGIN_DIR/things3.sh; $POPUP_OFF"
  drawing=off
)

sketchybar                                                    \
  --add item things3 q                                        \
  --set things3 "${things3[@]}"                               \
                                                              \
                                                              \
  --add item things3.complete popup.things3                   \
  --set      things3.complete "${things3_complete[@]}"        \
                                                              \
  --add item things3.show_today popup.things3                 \
  --set      things3.show_today "${things3_show_today[@]}"    \
                                                              \
  --add item things3.refresh popup.things3                  \
  --set      things3.refresh "${things3_refresh[@]}"          