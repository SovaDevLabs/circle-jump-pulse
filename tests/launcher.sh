#!/bin/sh
set -eu

root=$(CDPATH= cd -- "$(dirname "$0")/.." && pwd)
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
launcher=$root/click/start-circle-jump
if [ "$#" -gt 0 ]; then
    # Exercise the actual installed script even on cross-build runners.
    [ "$#" -eq 1 ]
    dpkg-deb -x "$1" "$tmp/app"
    launcher=$tmp/app/start-circle-jump
    test -x "$launcher"
    test -s "$tmp/app/circle_jump.pck"
    set -- "$tmp"/app/lib/*/bin/circle-jump
    [ "$#" -eq 1 ] && [ -x "$1" ] || exit 1
    test ! -e "$1-wayland"
fi

# A native runner may exit successfully without presenting a working window.
# Even with a Wayland display and such a runner on PATH, start X11 directly.
cat > "$tmp/circle-jump-wayland" <<'STUB'
#!/bin/sh
printf W >> "$LOG"
exit 0
STUB
cat > "$tmp/circle-jump" <<'STUB'
#!/bin/sh
set -eu
printf X >> "$LOG"
[ "$#" -eq 5 ] && [ "$1" = --main-pack ] && [ "$2" = circle_jump.pck ] &&
    [ "$3" = --fullscreen ] && [ "$4" = --test ] && [ "$5" = 'two words' ] || exit 2
if [ -n "$XDG_CACHE_HOME" ]; then
    test "$MESA_SHADER_CACHE_DIR" = "$XDG_CACHE_HOME/circlejumppulse.sovadev"
else
    test -z "${MESA_SHADER_CACHE_DIR:-}"
fi
exit "$STATUS"
STUB
chmod +x "$tmp"/circle-jump*

check() {
    : > "$tmp/log"
    status=0
    env -i PATH="$tmp" LOG="$tmp/log" DISPLAY=:0 WAYLAND_DISPLAY="$2" \
        XDG_CACHE_HOME="$3" STATUS="$4" "$launcher" --test 'two words' || status=$?
    actual="$(cat "$tmp/log"):$status"
    if [ "$actual" != "X:$4" ]; then
        echo "FAIL $1: expected X:$4, got $actual" >&2
        exit 1
    fi
    echo "PASS $1"
}

check mixed-display wayland-0 "$tmp/cache" 0
check x11-only '' '' 0
check propagate-error wayland-0 "$tmp/cache" 7
