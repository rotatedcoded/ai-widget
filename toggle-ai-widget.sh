#!/bin/bash

AI_CONFIG="$HOME/.config/quickshell/ai-widget"

if pgrep -f "quickshell.*ai-widget" > /dev/null; then
    pkill -f "quickshell.*ai-widget"
else
    nohup quickshell -c "$AI_CONFIG" >/dev/null 2>&1 & disown
fi
