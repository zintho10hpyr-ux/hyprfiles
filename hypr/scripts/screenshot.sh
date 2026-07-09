#!/usr/bin/env bash
#
# screenshot.sh — grim + slurp powered screenshot tool for Hyprland
#
# Usage:
#   screenshot.sh region   -> drag-select an area
#   screenshot.sh window   -> capture the focused window
#   screenshot.sh output   -> capture the whole active monitor
#
# Add --edit after the mode to open the result in satty for annotation.
#
# Requires: grim, slurp, wl-clipboard, libnotify, jq, hyprpicker (optional, for --freeze)

set -euo pipefail

SAVE_DIR="$HOME/Pictures/Screenshots"
mkdir -p "$SAVE_DIR"
FILE="$SAVE_DIR/$(date +%Y%m%d_%H%M%S).png"

MODE="${1:-region}"
EDIT="${2:-}"

notify() {
    notify-send -a "screenshot" -i "$FILE" "$1" "$2" 2>/dev/null
}

capture_region() {
    local geometry
    geometry=$(slurp -d) || exit 0   # user cancelled selection
    grim -g "$geometry" "$FILE"
}

capture_window() {
    local geometry
    geometry=$(hyprctl activewindow -j | jq -r '"\(.at[0]),\(.at[1]) \(.size[0])x\(.size[1])"')
    grim -g "$geometry" "$FILE"
}

capture_output() {
    grim "$FILE"
}

case "$MODE" in
    region) capture_region ;;
    window) capture_window ;;
    output) capture_output ;;
    *)
        echo "Usage: screenshot.sh [region|window|output] [--edit]" >&2
        exit 1
        ;;
esac

wl-copy < "$FILE"

if [[ "$EDIT" == "--edit" ]] && command -v satty &>/dev/null; then
    satty --filename "$FILE" --output-filename "$FILE" --copy-command wl-copy &
else
    notify "Screenshot saved" "$(basename "$FILE")"
fi