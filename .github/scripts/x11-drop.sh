#!/usr/bin/env bash
# Fork only: drag files from a GTK window onto a GPUI window with real pointer events.
# Run inside xvfb-run. Usage: x11-drop.sh OUT_DIR COUNT...
set -euo pipefail

out=$1
shift
mkdir -p "$out"
export LIBGL_ALWAYS_SOFTWARE=1 GDK_BACKEND=x11
unset WAYLAND_DISPLAY

openbox --sm-disable &
wm=$!
trap 'kill $(jobs -p) 2>/dev/null || true' EXIT
sleep 1

for count in "$@"; do
    echo "== $count files"
    ./target/debug/examples/dump_drop > "$out/gpui-$count.log" 2>&1 &
    app=$!
    python3 .github/scripts/x11-drop-source.py "$count" /tmp/photos/2026-12-holiday \
        > "$out/source-$count.log" 2>&1 &
    source=$!

    target=$(timeout 30 xdotool search --sync --onlyvisible --class dump-drop | head -1)
    from=$(timeout 30 xdotool search --sync --onlyvisible --name '^drop-source$' | head -1)
    xdotool windowmove --sync "$from" 720 420 || true
    sleep 2
    eval "$(xdotool getwindowgeometry --shell "$from" | sed 's/^/F_/')"
    eval "$(xdotool getwindowgeometry --shell "$target" | sed 's/^/T_/')"
    x0=$((F_X + F_WIDTH / 2)) y0=$((F_Y + F_HEIGHT / 2))
    x1=$((T_X + T_WIDTH / 2)) y1=$((T_Y + T_HEIGHT / 2))
    echo "drag $x0,$y0 -> $x1,$y1"

    xdotool mousemove "$x0" "$y0"
    sleep 0.3
    xdotool mousedown 1
    for step in $(seq 1 20); do
        xdotool mousemove $((x0 + (x1 - x0) * step / 20)) $((y0 + (y1 - y0) * step / 20))
        sleep 0.05
    done
    sleep 1
    xdotool mouseup 1
    sleep 2
    import -window root "$out/drop-$count.png"
    cat "$out/source-$count.log" "$out/gpui-$count.log"
    kill "$app" "$source"
    wait "$app" "$source" 2>/dev/null || true
done
kill "$wm"
