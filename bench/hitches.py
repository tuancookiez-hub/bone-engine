"""Which number of workers and which priority gives the fewest slow pictures on a busy PC: python bench/hitches.py [ROUNDS] [FOES]"""
import os, pathlib, statistics, subprocess, sys

here = pathlib.Path(__file__).resolve().parent.parent
rounds = int(sys.argv[1]) if len(sys.argv) > 1 else 4
foes = sys.argv[2] if len(sys.argv) > 2 else "50000"
ways = [(w, p) for w in (12, 8, 6, 4) for p in ("normal", "above")]
got = {w: [] for w in ways}
for r in range(rounds):
    for way in ways[r * 3 % 8:] + ways[:r * 3 % 8]:
        workers, priority = way
        p = subprocess.run([str(here / "out/survivors.exe"), "trial", foes, "600"], capture_output=True, text=True, timeout=120,
                           env=dict(os.environ, BLOOD_THREADS=str(workers)),
                           creationflags=subprocess.ABOVE_NORMAL_PRIORITY_CLASS if priority == "above" else 0)
        f = p.stderr.strip().split("|")
        slow = f[5].split("), ")[1].split()
        got[way].append((float(f[2]), float(f[5].split()[0]), 100 * int(slow[0]) / max(int(slow[2]), 1)))
print("| workers | priority | pictures a second, median (lowest) | worst picture, ms, median (highest) | too slow, %, median |\n|---|---|---|---|---|")
for (w, p), v in got.items():
    a, b, c = zip(*v)
    print(f"| {w} | {p} | {statistics.median(a):.0f} ({min(a):.0f}) | {statistics.median(b):.0f} ({max(b):.0f}) | {statistics.median(c):.1f} |")
