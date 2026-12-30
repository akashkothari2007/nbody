#!/bin/bash
# Records each N-Body simulation setup as an mp4 (window-only capture)
# Usage: ./record_all.sh [setup_name]   (no arg = all setups)

cd "$(dirname "$0")"

BINARY="./slow_simulations"
DURATION=18          # seconds per recording
FPS=30
PYTHON="/usr/bin/python3"   # system python has PyObjC

SETUPS=(collision figure8 pythagorean binary trojans saturn clumpy stream lens implode figure8moons butterfly moth yinyang goggles doublebinary rosette swarm)

# If a specific setup name was passed, only record that one
if [ -n "$1" ]; then
    SETUPS=("$1")
fi

# Helper: find the simulation window and return "x,y,w,h,windowID" (in points)
find_window() {
    $PYTHON -c "
import Quartz, time, sys
for _ in range(60):
    wl = Quartz.CGWindowListCopyWindowInfo(
        Quartz.kCGWindowListOptionOnScreenOnly,
        Quartz.kCGNullWindowID
    )
    for w in wl:
        name = w.get('kCGWindowName', '') or ''
        if 'N-Body' in name:
            b = w['kCGWindowBounds']
            print(f\"{int(b['X'])},{int(b['Y'])},{int(b['Width'])},{int(b['Height'])},{w['kCGWindowNumber']}\")
            sys.exit(0)
    time.sleep(0.1)
sys.exit(1)
"
}

record_one() {
    local setup="$1"
    echo "=== Recording: $setup ==="

    # launch the simulation
    $BINARY "$setup" &
    SIM_PID=$!
    sleep 2   # give the window time to appear

    # locate the window
    INFO=$(find_window)
    if [ $? -ne 0 ]; then
        echo "  [SKIP] window not found for $setup"
        kill $SIM_PID 2>/dev/null; wait $SIM_PID 2>/dev/null
        return 1
    fi

    IFS=',' read -r WX WY WW WH WID <<< "$INFO"
    echo "  window: ${WW}x${WH} at (${WX},${WY})  id=$WID"

    # Retina scale factor
    SCALE=$($PYTHON -c "from AppKit import NSScreen; print(int(NSScreen.mainScreen().backingScaleFactor()))")

    # pixel coords for ffmpeg crop (avfoundation captures at native pixel res)
    CW=$((WW * SCALE))
    CH=$((WH * SCALE))
    CX=$((WX * SCALE))
    CY=$((WY * SCALE))
    echo "  crop (px): ${CW}x${CH}+${CX}+${CY}  (scale=${SCALE}x)"

    # record with ffmpeg  –  capture screen, crop to window, encode h264
    ffmpeg -hide_banner -loglevel warning \
        -f avfoundation -framerate $FPS -capture_cursor 0 -i "2:none" \
        -vf "crop=${CW}:${CH}:${CX}:${CY}" \
        -c:v libx264 -preset fast -crf 22 -pix_fmt yuv420p \
        -t $DURATION -y "${setup}.mp4" &
    FF_PID=$!

    # wait for the recording to finish
    wait $FF_PID 2>/dev/null

    # kill the simulation
    kill $SIM_PID 2>/dev/null; wait $SIM_PID 2>/dev/null

    echo "  done -> ${setup}.mp4"
    echo ""
}

echo "Will record ${#SETUPS[@]} simulation(s), ${DURATION}s each."
echo ""

for setup in "${SETUPS[@]}"; do
    record_one "$setup"
done

echo "All done! Recordings saved in $(pwd)"
