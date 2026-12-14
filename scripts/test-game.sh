#!/bin/sh
set -eu

project_dir=$(CDPATH= cd -- "$(dirname "$0")/.." && pwd)
build_dir=$(CDPATH= cd -- "${1:?Pass the directory containing godot-editor and circle_jump.pck}" && pwd)
PULSE_TEST_HOME=$(mktemp -d)
trap 'rm -rf "$PULSE_TEST_HOME"' EXIT
export PULSE_TEST_HOME HOME="$PULSE_TEST_HOME" XDG_DATA_HOME="$PULSE_TEST_HOME/data"
export XDG_CACHE_HOME="$HOME/cache" XDG_CONFIG_HOME="$HOME/config"
mkdir -p "$XDG_DATA_HOME" "$XDG_CACHE_HOME" "$XDG_CONFIG_HOME"

set -- "$build_dir/godot-editor"
if [ "$(uname -m)" = aarch64 ]; then
    set -- xvfb-run -a -s '-screen 0 720x1280x24' "$@" --audio-driver Dummy
fi
log="$HOME/test.log"
if ! timeout 60 "$@" --resolution 480x854 --fixed-fps 60 \
        --main-pack "$build_dir/circle_jump.pck" --script "$project_dir/tests/regression.gd" >"$log" 2>&1; then
    cat "$log"
    exit 1
fi
cat "$log"
if grep -Eq '^(SCRIPT ERROR|ERROR|FAIL)[: ]' "$log"; then
    exit 1
fi
grep -Eq '^Pulse checks: [0-9]+, failures: 0$' "$log"
