#!/usr/bin/env python3
"""Session 7 worksheet: reads main.s + kernels.csv and prints, per kernel,
B/s, cycles/interaction, instructions/interaction (from the hot loop in main.s), IPC, error."""
import csv, re, sys

CLOCK_GHZ = 4.6          # assumed M5 P-core clock
N_SPEED = 16000          # N used for the speed numbers
N_ERR = 1000             # N used for the error number

FUNCS = {  # kernel -> function name in the asm
    "exact": "ComputeAccelerations", "neon": "ComputeAccelerationsNeon",
    "nodiv": "K_nodiv", "rsqrt0": "K_rsqrt0", "rsqrt1": "K_rsqrt1", "rsqrt2": "K_rsqrt2",
    "neonx4": "K_neonx4", "nodivx4": "K_nodivx4", "rsqrt0x4": "K_rsqrt0x4", "rsqrt1x4": "K_rsqrt1x4", "rsqrt2x4": "K_rsqrt2x4",
    "neonx4gm": "K_neonx4gm", "rsqrt0x4gm": "K_rsqrt0x4gm",
}
INSTR = re.compile(r"^\s+[a-z][a-z0-9.]*\b")          # an instruction line (tab + mnemonic)
VSUB = re.compile(r"^\s+fsub(\.4s\b|\s+v\d+\.4s)")      # vector subtract (Apple or GNU syntax)

def hot_loop(asm_lines, func):
    """Return (instructions in hot loop, j's per trip) for func, or None."""
    head = re.compile(r"^__?Z\d+" + func + r"R9Particles\w*:")
    start = next((i for i, l in enumerate(asm_lines) if head.match(l)), None)
    if start is None:
        return None
    end = next(i for i in range(start, len(asm_lines)) if ".cfi_endproc" in asm_lines[i])
    body = asm_lines[start:end]
    best = None
    label = None
    for i, l in enumerate(body):
        m = re.match(r"^([A-Za-z_.$][\w.$]*):", l)      # remember the most recent label
        if m:
            label = m.group(1)
        if "Inner Loop Header" not in l or label is None:
            continue
        count, vsubs = 0, 0
        for l2 in body[i + 1:]:
            if INSTR.match(l2):
                count += 1
                if VSUB.match(l2):
                    vsubs += 1
                if re.search(r"\bb(\.\w+)?\s+" + re.escape(label) + r"\b", l2):
                    break
        if vsubs and (best is None or vsubs > best[1]):   # hot loop = the widest vector loop
            best = (count, vsubs)                          # (scalar tail is kept unvectorized)
    if best is None:
        return None
    count, vsubs = best
    return count, vsubs // 2 * 4          # each group of 4 j's has one vector sub for dx and one for dy

def main(asm_path, csv_path):
    asm = open(asm_path).read().splitlines()
    rows = list(csv.DictReader(open(csv_path)))
    print(f"\nworksheet (1 thread, speed at N={N_SPEED}, error at N={N_ERR}, clock assumed {CLOCK_GHZ} GHz)\n")
    print(f"{'kernel':11} {'B/s':>6} {'cyc/int':>8} {'loop instr':>10} {'j/trip':>6} {'instr/int':>9} {'IPC':>5} {'rel err':>9}")
    for k in FUNCS:
        speed = [r for r in rows if r["kernel"] == k and int(r["n"]) == N_SPEED]
        err = [r for r in rows if r["kernel"] == k and int(r["n"]) == N_ERR]
        if not speed:
            continue
        bs = float(speed[0]["interactions_bs"])
        cyc = CLOCK_GHZ / bs
        hl = hot_loop(asm, FUNCS[k])
        if hl:
            n_instr, jpt = hl
            ipi = n_instr / jpt
            print(f"{k:11} {bs:6.2f} {cyc:8.3f} {n_instr:10d} {jpt:6d} {ipi:9.2f} {ipi / cyc:5.2f} {float(err[0]['rel_err']):9.1e}")
        else:
            print(f"{k:11} {bs:6.2f} {cyc:8.3f} {'?':>10} {'?':>6} {'?':>9} {'?':>5} {float(err[0]['rel_err']):9.1e}")
    print("\ncyc/int = cycles per interaction; instr/int = hot-loop instructions / j's per trip; IPC = instr/int / cyc/int")

if __name__ == "__main__":
    main(sys.argv[1] if len(sys.argv) > 1 else "build/main.s", sys.argv[2] if len(sys.argv) > 2 else "bench/results/kernels.csv")
