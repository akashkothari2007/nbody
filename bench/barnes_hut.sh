#!/bin/bash
# Barnes-Hut experiments: crossover vs brute force, theta sweep, per-core rate, particle order. Run: bash bench/barnes_hut.sh   (plugged in, heavy apps closed)
set -e
cd "$(dirname "$0")/.."   # run from the repo root
make -B
out=bench/results/barnes_hut.csv
echo "exp,mode,threads,n,ms_per_step,interactions_bs,checksum,kernel,rel_err,evals_per_step,theta" > "$out"
run() { exp=$1; shift; echo "  $exp: $*"; ./nbody --bench "$@" | grep '^CSV,' | cut -d, -f2- | sed "s/^/$exp,/" >> "$out"; }

echo "E1 crossover (15 threads, pool)"
export NB_NS=1000,2000,4000,8000,16000,32000,64000,128000
run E1 15 pool rsqrt0x4gm
run E1 15 pool bhsorted 0.5

echo "E2 theta sweep (N=64000, 15 threads)"
export NB_NS=64000
for th in 0.2 0.3 0.5 0.7 1.0; do run E2 15 pool bhsorted $th; done

echo "E3 + E4 per-core speed and layout (N=64000, 1 thread)"
run E3 1 static rsqrt0x4gm
run E3 1 static bh 0.5
run E3 1 static bhsorted 0.5
run E4 15 pool bh 0.5
run E4 15 pool bhsorted 0.5

python3 - "$out" <<'PY'
import csv, sys
R = list(csv.DictReader(open(sys.argv[1])))
f = lambda r, k: float(r[k])
print("\nE1 crossover: ms per step (15 threads)")
print(f"{'N':>7} {'brute':>9} {'BH':>9} {'BH faster by':>12}")
for n in sorted({int(r['n']) for r in R if r['exp'] == 'E1'}):
    b = next(r for r in R if r['exp'] == 'E1' and r['kernel'] == 'rsqrt0x4gm' and int(r['n']) == n)
    h = next(r for r in R if r['exp'] == 'E1' and r['kernel'] == 'bhsorted' and int(r['n']) == n)
    print(f"{n:7d} {f(b,'ms_per_step'):9.3f} {f(h,'ms_per_step'):9.3f} {f(b,'ms_per_step')/f(h,'ms_per_step'):11.1f}x")
print("\nE2 theta sweep (N=64000, 15 threads)")
print(f"{'theta':>5} {'ms/step':>8} {'evals/particle':>15} {'rel err':>9}")
for r in [r for r in R if r['exp'] == 'E2']:
    print(f"{f(r,'theta'):5.1f} {f(r,'ms_per_step'):8.2f} {f(r,'evals_per_step')/int(r['n']):15.0f} {f(r,'rel_err'):9.1e}")
print("\nE3 per-core: force evaluations per second (N=64000, 1 thread)")
for r in [r for r in R if r['exp'] == 'E3']:
    ev = f(r,'evals_per_step') / (f(r,'ms_per_step') / 1000) / 1e9
    print(f"{r['kernel']:11} {ev:6.2f} B evals/s   ({f(r,'ms_per_step'):8.1f} ms/step)")
print("\nE4 layout: walk particles in index order vs tree order (N=64000)")
for r in [r for r in R if r['exp'] in ('E3', 'E4') and r['kernel'].startswith('bh')]:
    print(f"{r['kernel']:9} {r['threads']:>2} threads  {f(r,'ms_per_step'):8.2f} ms/step")
PY
