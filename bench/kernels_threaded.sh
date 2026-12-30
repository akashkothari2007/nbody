#!/bin/bash
# Does the faster per-core kernel carry through to all cores?
# exact vs rsqrt0x4, pool mode, 1..15 threads. Run: bash bench/kernels_threaded.sh
set -e
cd "$(dirname "$0")/.."   # run from the repo root
make -B
out=bench/results/kernels_threaded.csv
echo "mode,threads,n,ms_per_step,interactions_bs,checksum,kernel,rel_err,evals_per_step,theta" > "$out"
for k in exact rsqrt0x4; do
  for t in 1 2 3 4 5 6 8 10 12 15; do
    echo "running $k, $t threads..."
    ./nbody --bench "$t" pool "$k" | grep '^CSV,' | cut -d, -f2- >> "$out"
  done
done
python3 - "$out" <<'PY'
import csv, sys
rows = [r for r in csv.DictReader(open(sys.argv[1])) if int(r["n"]) == 16000]
get = lambda k, t: next(float(r["interactions_bs"]) for r in rows if r["kernel"] == k and int(r["threads"]) == t)
ts = sorted({int(r["threads"]) for r in rows})
e1, r1 = get("exact", 1), get("rsqrt0x4", 1)
top = max(get(k, t) for k in ("exact", "rsqrt0x4") for t in ts)
print("\nN=16000, pool mode. B/s = billion interactions/s. demand = rsqrt0x4 B/s x 12 bytes (all cores)\n")
print(f"{'thr':>3} {'exact':>6} {'rsqrt0':>6} {'ratio':>5} {'spdup e':>7} {'spdup r':>7} {'demand':>8}   chart (# exact, = rsqrt0x4)")
for t in ts:
    e, r = get("exact", t), get("rsqrt0x4", t)
    bar_e = "#" * round(40 * e / top)
    bar_r = "=" * round(40 * r / top)
    print(f"{t:3d} {e:6.1f} {r:6.1f} {r/e:5.2f} {e/e1:6.1f}x {r/r1:6.1f}x {r*12:6.0f}GB/s   {bar_e}")
    print(f"{'':59}{bar_r}")
print("\nratio = rsqrt0x4 / exact at the same thread count (1-thread ratio = per-core gain)")
print("if ratio shrinks as threads grow, something shared (memory/L2) is starting to limit the faster kernel")
PY
