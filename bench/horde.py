"""The horde in Blood and in Bevy, in turns, both before other programs: python bench/horde.py [ROUNDS] [STEPS] [FOES ...]"""
import os, pathlib, statistics, subprocess, sys

here = pathlib.Path(__file__).resolve().parent.parent
rounds, steps = int(sys.argv[1]) if len(sys.argv) > 1 else 3, sys.argv[2] if len(sys.argv) > 2 else "300"
sizes = sys.argv[3:] or ["1000", "10000", "50000", "100000"]
sheet = str(here / "out/sheet.bin")
subprocess.run([str(here / "out/survivors.exe"), "sheet", sheet], check=True)
bevy = str(here / "rival-bevy/target/release/horde.exe")
ways = {"blood": ([str(here / "out/survivors.exe"), "trial"], ""), "blood-entities": ([str(here / "out/survivors.exe"), "parts"], ""), "bevy": ([bevy], ""), "bevy-all": ([bevy], "all")}
got = {}
for r in range(rounds):
    names = list(ways)
    for n in sizes:
        for name in names[r % len(names):] + names[:r % len(names)]:
            command, way = ways[name]
            args = command + [n, steps] + ([] if name.startswith("blood") else [sheet])
            try:
                p = subprocess.run(args, capture_output=True, text=True, encoding="utf-8", errors="replace", timeout=240, env=dict(os.environ, TRY=way), creationflags=subprocess.ABOVE_NORMAL_PRIORITY_CLASS)
                line = [l for l in p.stderr.splitlines() if l.startswith(("survivors|", "parts|", "bevy|"))][0]
            except (subprocess.TimeoutExpired, IndexError):
                line = "failed"
            print(r, name, line, flush=True)
            if line != "failed":
                got.setdefault((n, name), []).append(float(line.split("|")[2]))
print("\n| foes | program | pictures a second, median (lowest to highest) |\n|---|---|---|")
for (n, name), v in got.items():
    print(f"| {n} | {name} | {statistics.median(v):.0f} ({min(v):.0f} to {max(v):.0f}), {len(v)} of {rounds} |")
