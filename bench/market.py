"""The horde in Bone Engine and in five other engines, in turns: python bench/market.py [ROUNDS] [STEPS] [FOES ...]
The others are in ../rivals and ../rival-bevy, built into F:/bone-rivals (release builds, no waiting for the screen)."""
import os, pathlib, statistics, subprocess, sys
here = pathlib.Path(__file__).resolve().parent.parent
built = pathlib.Path(os.environ.get("BONE_RIVALS", "F:/bone-rivals"))
rounds, steps = int(sys.argv[1]) if len(sys.argv) > 1 else 5, sys.argv[2] if len(sys.argv) > 2 else "300"
sizes = sys.argv[3:] or ["10000", "50000"]
raw, png, note = str(built / "sheet.bin"), str(here / "rivals/phaser/sheet.png"), built / "love.txt"
ways = {
    "bone": lambda n: [here / "out/survivors.exe", "parts", n, steps],
    "bevy": lambda n: [here / "rival-bevy/target/release/horde.exe", n, steps, raw],
    "godot": lambda n: [built / "godot/horde.exe", "--", n, steps, png],
    "monogame": lambda n: [built / "monogame/horde.exe", n, steps, raw],
    "love": lambda n: [built / "love-dl/x/love-11.5-win64/lovec.exe", here / "rivals/love", n, steps, raw, note],
    "phaser": lambda n: [sys.executable, here / "rivals/phaser/run.py", n, steps],
}
env = dict(os.environ, TRY="", SDL_WINDOW_ACTIVATE_WHEN_SHOWN="0", SDL_WINDOW_NO_ACTIVATION_WHEN_SHOWN="1")
heads = ("parts|", "bevy|", "godot|", "monogame|", "love|", "phaser|")
got = {}
for r in range(rounds):
    names = list(ways)
    for n in sizes:
        for name in names[r % len(names):] + names[:r % len(names)]:
            note.unlink(missing_ok=True)
            try:
                p = subprocess.run([str(x) for x in ways[name](n)], capture_output=True, text=True, encoding="utf-8", errors="replace", timeout=300, env=env, cwd=str(built / "godot") if name == "godot" else str(here), creationflags=subprocess.ABOVE_NORMAL_PRIORITY_CLASS)
                line = [l for l in (p.stderr + "\n" + p.stdout + "\n" + (note.read_text() if note.exists() else "")).splitlines() if l.startswith(heads)][0]
            except (subprocess.TimeoutExpired, IndexError):
                line = "failed"
            print(r, name, line, flush=True)
            if line != "failed": got.setdefault((n, name), []).append(float(line.split("|")[2]))
print("\n| foes | engine | frames per second, median (lowest to highest) |\n|---|---|---|")
for (n, name), v in got.items(): print(f"| {n} | {name} | {statistics.median(v):.1f} ({min(v):.1f} to {max(v):.1f}), {len(v)} of {rounds} |")
