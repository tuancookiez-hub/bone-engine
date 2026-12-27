"""All rivals in turns: python bench/race.py [ROUNDS] [SECONDS]. Prints the median, lowest and highest pictures a second, and the most memory used."""
import ctypes, glob, os, pathlib, statistics, subprocess, sys, threading, time
from ctypes import wintypes

here = pathlib.Path(__file__).resolve().parent.parent
rounds = int(sys.argv[1]) if len(sys.argv) > 1 else 3
seconds = sys.argv[2] if len(sys.argv) > 2 else "4"
godot = [p for p in glob.glob(os.path.expandvars(r"%LOCALAPPDATA%\Microsoft\WinGet\Packages\GodotEngine*\*.exe")) if "console" not in p][0]
ways = {
    "blood": lambda n: [str(here / "out/bench.exe"), str(n), seconds],
    # Each picture with a colour of its own, and all the same, which Bevy draws much faster.
    "bevy": lambda n: [str(here / "rival-bevy/target/release/rival-bevy.exe"), str(n), seconds],
    "bevy-one-colour": lambda n: [str(here / "rival-bevy/target/release/rival-bevy.exe"), str(n), seconds],
    "godot-nodes": lambda n: [godot, "--path", str(here / "rival-godot"), "--", str(n), seconds, "nodes"],
    "godot-multi": lambda n: [godot, "--path", str(here / "rival-godot"), "--", str(n), seconds, "multi"],
}


class Memory(ctypes.Structure):
    _fields_ = [("cb", wintypes.DWORD), ("faults", wintypes.DWORD)] + [(n, ctypes.c_size_t) for n in ("peak_ws", "ws", "a", "b", "c", "d", "pagefile", "peak_private")]


ask = ctypes.WinDLL("psapi").GetProcessMemoryInfo
ask.argtypes = [wintypes.HANDLE, ctypes.POINTER(Memory), wintypes.DWORD]


class Times(ctypes.Structure):
    _fields_ = [("low", wintypes.DWORD), ("high", wintypes.DWORD)]


def load():
    """How busy the processor is with other things, in percent, over one second."""
    def now():
        t = [Times() for _ in range(3)]
        ctypes.windll.kernel32.GetSystemTimes(*(ctypes.byref(x) for x in t))
        return [x.high * 2**32 + x.low for x in t]
    a = now()
    time.sleep(1)
    b = now()
    idle, both = b[0] - a[0], b[1] - a[1] + b[2] - a[2]
    return round(100 * (1 - idle / both))


def run(name, n):
    p = subprocess.Popen(ways[name](n), stdout=subprocess.PIPE, stderr=subprocess.STDOUT, env=dict(os.environ, TRY="white" if name == "bevy-one-colour" else ""), text=True, encoding="utf-8", errors="replace")
    try:
        out, _ = p.communicate(timeout=120)
    except subprocess.TimeoutExpired:
        p.kill()
        p.communicate()
        return None
    m = Memory(cb=ctypes.sizeof(Memory))
    ask(int(p._handle), ctypes.byref(m), m.cb)
    line = [l for l in out.splitlines() if l.startswith(name.removesuffix("-one-colour") + "|")]
    return (float(line[0].split("|")[2]), m.peak_ws / 1e6) if line else None


got = {}
for r in range(rounds):
    for n in (1000, 10000, 100000):
        names = list(ways)
        for name in names[r % len(names):] + names[: r % len(names)]:
            busy = load()
            v = run(name, n)
            got.setdefault((n, name), []).append(v)
            print(r, n, name, v, f"busy {busy} %", flush=True)
print("\n| beads | program | pictures a second, median (lowest to highest) | most memory, MB |\n|---|---|---|---|")
for (n, name), all_ in got.items():
    ok = [v for v in all_ if v]
    if not ok:
        print(f"| {n} | {name} | failed | |")
        continue
    f = [v[0] for v in ok]
    print(f"| {n} | {name} | {statistics.median(f):.0f} ({min(f):.0f} to {max(f):.0f}), {len(ok)} of {len(all_)} | {statistics.median(v[1] for v in ok):.0f} |")
