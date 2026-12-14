#!/bin/sh
set -eu

root=$(CDPATH= cd -- "$(dirname "$0")/.." && pwd)
bin=$(mktemp -d)
trap 'rm -rf "$bin"' EXIT

# The only engines on PATH are these two stubs. Record every invocation,
# including a broken one that might otherwise be hidden by a fallback.
cat > "$bin/circle-jump" <<'STUB'
#!/bin/sh
set -eu
if [ "$#" -ne 5 ] || [ "$1" != --main-pack ] || [ "$2" != circle_jump.pck ] ||
        [ "$3" != --fullscreen ] || [ "$4" != --test ] || [ "$5" != 'two words' ]; then
    printf 'bad args' >> "$LOG"
    exit 2
fi
if [ "${0##*/}" = circle-jump-wayland ]; then
    printf W >> "$LOG"
    [ "${SDL_VIDEODRIVER:-}" = wayland ] && [ "${SDL_TOUCH_MOUSE_EVENTS:-}" = 1 ] || exit 3
    if [ "$WL_EXIT" = TERM ]; then kill -TERM "$$"; fi
    exit "$WL_EXIT"
fi
printf X >> "$LOG"
exit "$X_EXIT"
STUB
chmod +x "$bin/circle-jump"
ln -s circle-jump "$bin/circle-jump-wayland"

check() {
    : > "$bin/log"
    status=0
    env -i PATH="$bin" LOG="$bin/log" WAYLAND_DISPLAY="$2" PULSE_FORCE_X11="$3" \
        WL_EXIT="$4" X_EXIT="$5" "$root/click/start-circle-jump" --test 'two words' \
        2>"$bin/stderr" || status=$?
    actual="$(cat "$bin/log"):$status"
    if [ "$actual" != "$6" ]; then
        cat "$bin/stderr" >&2
        echo "FAIL $1: expected $6, got $actual" >&2
        exit 1
    fi
    echo "PASS $1"
}

# Case, display, force X11, Wayland exit, X11 exit, expected calls and status.
check native     wayland-0 0 0    9 W:0
check terminated wayland-0 0 TERM 9 W:143
check init-error wayland-0 0 1    0 WX:0
check missing-so wayland-0 0 127  7 WX:7
check force-x11  wayland-0 1 0    0 X:0
check no-display ''        0 0    8 X:8
unlink "$bin/circle-jump-wayland"
check no-engine  wayland-0 0 0    0 X:0
