#!/bin/bash
# How many particles can we simulate at 60 fps? Finds the largest N whose physics step
# fits in one 60 fps frame (16.7 ms), for the best brute-force kernel and for Barnes-Hut.
# Physics only (headless): drawing costs extra on top. Run: bash bench/max_particles.sh
set -e
cd "$(dirname "$0")/.."
make -B >/dev/null
THREADS=${THREADS:-15}
BUDGET_MS=16.7
out=bench/results/max_particles.csv
echo "kernel,threads,max_particles_60fps,ms_per_step_at_max" > "$out"

step_ms() {  # $1 kernel, $2 N -> ms per physics step
  NB_NS=$2 NB_NOCHECK=1 NB_ITERS=5 ./nbody --bench "$THREADS" pool "$1" 0.5 | grep '^CSV,' | cut -d, -f5
}

search() {  # $1 kernel, $2 lo (fits), $3 hi (doesn't fit)
  local k=$1 lo=$2 hi=$3 ms_lo
  ms_lo=$(step_ms "$k" "$lo")
  while [ $((hi - lo)) -gt 1000 ]; do
    mid=$(( (lo + hi) / 2 ))
    ms=$(step_ms "$k" "$mid")
    echo "  $k N=$mid -> ${ms} ms"
    if awk "BEGIN{exit !($ms <= $BUDGET_MS)}"; then lo=$mid; ms_lo=$ms; else hi=$mid; fi
  done
  echo "$k,$THREADS,$lo,$ms_lo" >> "$out"
  printf "%-12s %8d particles  (%.1f ms per step)\n" "$k" "$lo" "$ms_lo" >> /tmp/maxp_summary.txt
}

rm -f /tmp/maxp_summary.txt
echo "brute force (rsqrt0x4gm), $THREADS threads"
search rsqrt0x4gm 8000 80000
echo "Barnes-Hut (bhsorted, theta 0.5), $THREADS threads"
search bhsorted 16000 600000
echo
echo "largest N with a physics step under $BUDGET_MS ms (60 fps), $THREADS threads:"
cat /tmp/maxp_summary.txt
echo "-> $out"
echo
echo "see it live:  ./nbody --kernel bhsorted --threads $THREADS --particles <N>"
