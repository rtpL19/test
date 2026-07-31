#!/bin/bash

source "$CONFIG_DIR/globalstyles.sh"

IS_RUNNING=$(osascript -e 'application "Music" is running' 2>/dev/null)

# 2. Handle click using the pre-fetched running state
if [ "$SENDER" = "mouse.clicked" ]; then
    if [ "$IS_RUNNING" = "true" ]; then
        osascript -e 'tell application "Music" to playpause'
    else
        osascript -e 'tell application "Music" to activate'
    fi
fi

if [ "$IS_RUNNING" != "true" ]; then
    sketchybar --set "$NAME" \
        label=":music:" \
        label.font="sketchybar-app-font:Regular:17.0" \
        label.color=0xffff4d8d \
        drawing=on
    exit 0
fi

RESULT=$(osascript \
  -e 'if application "Music" is running then' \
  -e '  tell application "Music"' \
  -e '    if player state is playing or player state is paused then' \
  -e '      return (player state as string) & "|||" & (artist of current track) & " — " & (name of current track)' \
  -e '    end if' \
  -e '  end tell' \
  -e 'end if' 2>/dev/null)

if [ -z "$RESULT" ]; then
    exit 0
fi

STATE="${RESULT%%|||*}"
TRACK="${RESULT##*|||}"

# Set label color and icon based on playback state
if [ "$STATE" = "playing" ]; then
    COLOR=0xffff4d8d
    ICON="󰎆"
else
    COLOR=0xff914258
    ICON="󰐊"
fi

sketchybar --set "$NAME" \
    label="$ICON  $TRACK" \
    label.font="$FONT:Bold:15" \
    label.color="$COLOR" \
    drawing=on