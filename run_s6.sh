#!/bin/bash
# Session 6 experiments: static vs dynamic vs pool, across thread counts.
# Run from the nbody folder: ./run_s6.sh   (laptop plugged in, other apps closed)
set -e
cd "$(dirname "$0")"
make -B
out=results_s6.csv
echo "mode,threads,n,ms_per_step,interactions_bs,checksum" > "$out"
for mode in static dynamic pool; do
  for t in 1 2 3 4 5 6 8 10 12 15; do
    echo "running $mode with $t threads..."
    ./nbody --bench "$t" "$mode" | grep '^CSV,' | cut -d, -f2- >> "$out"
  done
done
echo
echo "checksum check (each N should have exactly 1 distinct checksum):"
tail -n +2 "$out" | awk -F, '{k[$3","$6]=1} END {for (x in k) {split(x,a,","); c[a[1]]++} for (n in c) print "  N=" n ": " c[n] " distinct" }' | sort -t= -k2 -n
echo
echo "done -> $out"
