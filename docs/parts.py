"""Writes docs/parts/*.md, one page for every part of the engine, from the words on top of each file and before each function:  python docs/parts.py"""
import pathlib, re

root = pathlib.Path(__file__).resolve().parent.parent
out = root / "docs" / "parts"
out.mkdir(exist_ok=True)
for old in out.glob("*.md"): old.unlink()
GROUPS = [("Beginning, keys and window", r"start|game|keys|pads|fingers|thumbs|actions|gestures|window\w*|button|system|quiet|film|replay|crash|pack|loading|keep|save\w*|clock\w*|speed|timeline|dice"),
    ("2D", r"sprite\w*|image\w*|camera|tiles\w*|shapes|shape_free|curve\w*|lights2|particles|runner|effect|draw\w*"),
    ("3D", r"solid\w*|mesh\w*|space|sky\w*|glow|decal|screens|cloth|particles3|sheet\w*|gltf\w*|obj|packed|board|pick"),
    ("Figures", r"skin\w*"), ("Physics", r"body\w*|hull\w*|step_back|show_shapes"), ("Words and menus", r"text\w*|words\w*|menu\w*"), ("Sound", r"sound\w*"),
    ("Entities and rules", r"entities\w*|grid|state|messages|family|mood|plan"), ("Finding ways", r"path\w*"), ("Playing together", r"net\w*"),
    ("Scenes and tools", r"scene\w*"), ("Phones", r"phone\w*|objc|java\w*"), ("Everything else", r".*")]
pages, count = {name: [] for name, _ in GROUPS}, 0

for f in sorted((root / "games").glob("*.blood")):
    if f.stem == "package" or f.stem.endswith("tests"): continue
    lines = f.read_text("utf-8").splitlines()
    top = []
    for l in lines:
        if not l.startswith("///"): break
        top.append(l[3:].removeprefix(" "))
    parts, words, depth_open = [], [], False
    body = lines[len(top):]
    for i, l in enumerate(body):
        if l.startswith("///"): words.append(l[3:].strip()); continue
        if l.startswith("@"): continue
        if re.match(r"pub (fn|struct|enum|const)\b", l):
            if l.startswith("pub fn"): sign = re.sub(r"\s*\{\s*(?!.*needs).*$", "", l) if "needs {" not in l and "fails {" not in l else re.sub(r"((?:needs|fails) \{[^}]*\}).*$", r"\1", l)
            elif l.startswith("pub const"): sign = l.split(" = ")[0]
            elif l.rstrip().endswith("{"):
                rows = [l]
                for x in body[i + 1:]:
                    s = x.strip()
                    if l.startswith("pub struct") and not x.startswith("}") and not s.startswith(("pub ", "//")):
                        while rows[-1].strip().startswith("//"): rows.pop()
                    elif not s.startswith("priv "): rows.append(x)
                    if x.startswith("}"): break
                sign = "\n".join(rows)
            else: sign = re.sub(r",? priv [^,}]*(?:\[[^\]]*\])?(?=[,}])", "", l)
            parts.append((" ".join(words), sign.rstrip()))
        words = []
    if not parts: continue
    count += len(parts)
    text = [f"# {f.stem}", "", *top, ""]
    for w, s in parts: text += ["", *([w, ""] if w else []), "```blood", s, "```"]
    text += ["", f"In [`games/{f.name}`](../../games/{f.name})."]
    (out / f"{f.stem}.md").write_text("\n".join(text) + "\n", "utf-8", newline="\n")
    first = re.split(r"(?<=[.:])\s", " ".join(top[:2]).strip())[0].rstrip(":.") if top else ""
    group = next(name for name, words_ in GROUPS if re.fullmatch(words_, f.stem))
    pages[group].append(f"- [{f.stem}]({f.stem}.md)" + (f": {first}" if first else ""))
index = ["# Every part of the engine", "", "Written from the code by `python docs/parts.py`. To begin, read the [lessons](../GUIDE.md).", ""]
for name, rows in pages.items():
    if rows: index += [f"## {name}", "", *rows, ""]
(out / "README.md").write_text("\n".join(index), "utf-8", newline="\n")
print(sum(map(len, pages.values())), "pages,", count, "things")
