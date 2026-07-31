#!/bin/bash

# Temporary state file paths
STATE_FILE="/tmp/sketchybar_tomito_state"
PREV_TIME_FILE="/tmp/sketchybar_tomito_prev_time"
PREV_ACTIVITY_FILE="/tmp/sketchybar_tomito_prev_activity"

ICON_RUNNING="􀖇"
ICON_PAUSED="􀀁"

# Color definitions
COLOR_RED_ACTIVE="0xffff2a4b"
COLOR_RED_MUTED="0xff9e102d"     # Rich, deep red for paused work sessions

COLOR_GREEN_ACTIVE="0xff50c878"
COLOR_GREEN_MUTED="0xff2d731e"   # Rich, deep green for paused breaks

# Helper function to generate background color with 0x55 alpha
get_bg_color() {
  local fg_color="$1"
  # Strips "0xff" or "0x" and prepends "0x55"
  echo "0x55${fg_color#0x??}"
}

# ---------------------------------------------------
# Helper function to send macOS system notifications
# ---------------------------------------------------
send_notification() {
  local title="$1"
  osascript -e "display notification with title \"$title\" sound name \"Glass\""
}

# Helper function to check if an activity string represents a break
is_break_activity() {
  case "$1" in
    Break|break|shortBreak|longBreak) return 0 ;;
    *) return 1 ;;
  esac
}

# ---------------------------------------------------
# Handle Click Event
# ---------------------------------------------------
if [ "$SENDER" = "mouse.clicked" ]; then
  if ! pgrep -x "Tomito" >/dev/null; then
    # Launch Tomito if it's not running
    open -a "Tomito"
  else
    # Read stored running state ("running" or "paused")
    LAST_STATE=$(cat "$STATE_FILE" 2>/dev/null)

    if [ "$LAST_STATE" = "running" ]; then
      osascript -e 'tell application "Tomito" to pause'
      echo "paused" > "$STATE_FILE"
    else
      osascript -e 'tell application "Tomito" to start'
      echo "running" > "$STATE_FILE"
    fi
  fi

  sketchybar --trigger update_tomito
  exit 0
fi

# ---------------------------------------------------
# Check if Tomito is running
# ---------------------------------------------------
if ! pgrep -x "Tomito" >/dev/null; then
  BG_COLOR=$(get_bg_color "$COLOR_RED_MUTED")
  sketchybar --set "$NAME" \
    icon="$ICON_PAUSED" \
    label="--:--" \
    icon.color="$COLOR_RED_MUTED" \
    label.color="$COLOR_RED_MUTED" \
    background.color="$BG_COLOR"
  rm -f "$STATE_FILE" "$PREV_TIME_FILE" "$PREV_ACTIVITY_FILE"
  exit 0
fi

# Helper function
get_time() {
  osascript -e 'tell application "Tomito" to getRemainingTime' 2>/dev/null
}

# ---------------------------------------------------
# Handle Bar Display / Refresh
# ---------------------------------------------------
REMAINING=$(get_time)
ACTIVITY=$(osascript -e 'tell application "Tomito" to getCurrentActivityType' 2>/dev/null)

if [ -n "$REMAINING" ] && [ "$REMAINING" != "missing value" ]; then
  PREV_TIME=$(cat "$PREV_TIME_FILE" 2>/dev/null)
  PREV_ACTIVITY=$(cat "$PREV_ACTIVITY_FILE" 2>/dev/null)

  # Store current time & activity for next tick comparison
  echo "$REMAINING" > "$PREV_TIME_FILE"
  echo "$ACTIVITY" > "$PREV_ACTIVITY_FILE"

  # Determine if timer is running or paused
  if [ -n "$PREV_TIME" ] && [ "$PREV_TIME" != "$REMAINING" ]; then
    CURRENT_ICON="$ICON_RUNNING"
    IS_RUNNING=true
    echo "running" > "$STATE_FILE"
  else
    CURRENT_ICON="$ICON_PAUSED"
    IS_RUNNING=false
    echo "paused" > "$STATE_FILE"
  fi

  # ---------------------------------------------------
  # Check for Activity / Session Mode Switch
  # ---------------------------------------------------
  if [ -n "$PREV_ACTIVITY" ] && [ "$PREV_ACTIVITY" != "$ACTIVITY" ]; then
    if is_break_activity "$ACTIVITY"; then
      # Transitioned from Work -> Break
      send_notification "Session Over" 
    else
      # Transitioned from Break -> Work
      send_notification "Break Over"
    fi
  fi

  # Determine color based on activity type & running state
  if is_break_activity "$ACTIVITY"; then
    if [ "$IS_RUNNING" = true ]; then
      ICON_COLOR="$COLOR_GREEN_ACTIVE"
    else
      ICON_COLOR="$COLOR_GREEN_MUTED"
    fi
  else
    if [ "$IS_RUNNING" = true ]; then
      ICON_COLOR="$COLOR_RED_ACTIVE"
    else
      ICON_COLOR="$COLOR_RED_MUTED"
    fi
  fi

  BG_COLOR=$(get_bg_color "$ICON_COLOR")

  sketchybar --set "$NAME" \
    icon="$CURRENT_ICON" \
    label="$REMAINING" \
    icon.color="$ICON_COLOR" \
    label.color="$ICON_COLOR" \
    background.color="$BG_COLOR"
else
  BG_COLOR=$(get_bg_color "$COLOR_RED_MUTED")
  sketchybar --set "$NAME" \
    icon="$ICON_PAUSED" \
    label="--:--" \
    icon.color="$COLOR_RED_MUTED" \
    label.color="$COLOR_RED_MUTED" \
    background.color="$BG_COLOR"
  rm -f "$STATE_FILE" "$PREV_TIME_FILE" "$PREV_ACTIVITY_FILE"
fi