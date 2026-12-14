#!/bin/sh
set -eu

if [ "$#" -ne 3 ]; then
    echo "Usage: $0 /path/to/graphical-godot before.pck after.pck" >&2
    exit 2
fi
project_dir=$(CDPATH= cd -- "$(dirname "$0")/.." && pwd)
temp=$(mktemp -d)
trap 'rm -rf "$temp"' EXIT
export LIBGL_ALWAYS_SOFTWARE=1

capture() {
    export HOME="$temp/$1" XDG_DATA_HOME="$temp/$1/data" PULSE_FRAMES="$temp/$1/frames"
    export XDG_CACHE_HOME="$HOME/cache" XDG_CONFIG_HOME="$HOME/config"
    mkdir -p "$PULSE_FRAMES" "$XDG_DATA_HOME" "$XDG_CACHE_HOME" "$XDG_CONFIG_HOME"
    timeout 60 xvfb-run -a -s '-screen 0 720x1280x24' "$2" --audio-driver Dummy \
        --resolution 720x1280 --fixed-fps 60 --main-pack "$3" --script "$project_dir/tests/capture.gd"
    # Reject blank or frozen frames even if they match between builds.
    [ "$(sha256sum "$PULSE_FRAMES"/*.png | cut -d' ' -f1 | sort -u | wc -l)" -eq 5 ]
}
capture before "$1" "$2"
capture after "$1" "$3"
for scene in menu orbit pause resume flight; do
    cmp "$temp/before/frames/$scene.png" "$temp/after/frames/$scene.png"
    echo "PASS $scene"
done
