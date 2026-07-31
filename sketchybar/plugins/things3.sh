#!/bin/bash

# Fetch the name of the first to-do in the "Today" list using AppleScript

FIRST_TODO=$(osascript \
  -e 'if application "Things" is running then' \
  -e '  tell application "Things"' \
  -e '    set todoCount to count of to dos of list "Today"' \
  -e '    if todoCount >= 1 then' \
  -e '      set firstTodo to name of item 1 of to dos of list "Today"' \
  -e '      return firstTodo' \
  -e '    else' \
  -e '      return "No Tasks"' \
  -e '    end if' \
  -e '  end tell' \
  -e 'else' \
  -e '  return "Things Offline"' \
  -e 'end if' 2>/dev/null)

# Format label with checkbox icon based on state
if [ "$FIRST_TODO" != "No Tasks" ] && [ "$FIRST_TODO" != "Things Offline" ]; then
  sketchybar --set things3 label="󰄱  $FIRST_TODO" label.color=0xff90a0ff
else
  sketchybar --set things3 label="$FIRST_TODO" label.color=0xff7c85aa
fi

# Toggle the "Complete Task" item depending on whether a task is active
if [ "$FIRST_TODO" != "No Tasks" ] && [ "$FIRST_TODO" != "Things Offline" ]; then
  sketchybar --set things3.complete drawing=on
else
  sketchybar --set things3.complete drawing=off
fi