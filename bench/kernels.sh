#!/bin/bash
# Single-core kernel comparison: bench every force kernel on 1 thread, print the worksheet table.
# Run from anywhere: bash bench/kernels.sh   (laptop plugged in, heavy apps closed)
set -e
cd "$(dirname "$0")/.."   # run from the repo root
make -B
make asm   # build/main.s, for the instruction counts
out=bench/results/kernels.csv
echo "mode,threads,n,ms_per_step,interactions_bs,checksum,kernel,rel_err,evals_per_step,theta" > "$out"
for k in exact neon nodiv rsqrt0 rsqrt1 rsqrt2 neonx4 nodivx4 rsqrt0x4 rsqrt1x4 rsqrt2x4 neonx4gm rsqrt0x4gm; do
  echo "running $k..."
  ./nbody --bench 1 static "$k" | grep '^CSV,' | cut -d, -f2- >> "$out"
done
python3 bench/kernel_table.py build/main.s "$out"
