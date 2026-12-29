"""Makes out/compare.html, a page to look at, from COMPARE.md:  python docs/compare_page.py"""
import html, pathlib, re

CSS = """:root{color-scheme:dark}*{box-sizing:border-box}body{margin:0;background:#0b0b0c;color:#ececee;font:15px/1.5 "Segoe UI",system-ui,sans-serif}
main{max-width:880px;margin:auto;padding:36px 20px 80px}h1{font-size:28px;font-weight:500;letter-spacing:-.025em;margin:0 0 6px}p{color:#9a9aa2;margin:0 0 18px}
.sum{display:flex;gap:32px;margin:22px 0}.sum div{color:#9a9aa2}.sum strong{display:block;color:#ececee;font-size:30px;font-weight:500;letter-spacing:-.025em;line-height:1.2}
nav{position:sticky;top:0;background:#0b0b0c;padding:12px 0;display:flex;gap:8px;flex-wrap:wrap;z-index:1}button{font:inherit;color:#b8b8c0;background:#17171a;border:1px solid #2a2a2f;border-radius:8px;padding:6px 14px;cursor:pointer}button.on{color:#0b0b0c;background:#ececee}button:focus-visible{outline:2px solid #e5484d}
h2{font-size:17px;font-weight:500;margin:34px 0 6px;display:flex;justify-content:space-between}h2 span{color:#85858d;font-weight:400;font-size:14px}
table{width:100%;border-collapse:collapse}th{font-weight:400;color:#85858d;font-size:13px;text-align:center;padding:4px;width:62px}th:first-child{text-align:left;width:auto}
td{border-top:1px solid #1f1f23;padding:8px 4px;text-align:center;vertical-align:top}td:first-child{text-align:left;padding-right:12px}small{display:block;color:#85858d;font-size:13px}
i{font-style:normal;font-size:12px;color:#ff8a8d;margin-left:8px}i.new{color:#9a9aa2}b{font-weight:600}.y{color:#ececee}.p{color:#d6a94a}.n{color:#e5484d}.u{color:#5c5c64}
.t td,.t th{text-align:left;width:auto}.t td{padding-right:14px}[hidden]{display:none}"""
JS = """document.querySelectorAll("nav button").forEach(b=>b.onclick=()=>{document.querySelectorAll("nav button").forEach(x=>x.classList.toggle("on",x==b));const f=b.dataset.f;
document.querySelectorAll("tr[data-u]").forEach(r=>{const u=r.dataset.u;r.hidden=!(f=="all"||f=="gap"&&u!="y"||f=="star"&&r.dataset.s=="1"&&u!="y"||f=="have"&&u=="y")});
document.querySelectorAll("section:not(.t)").forEach(s=>s.hidden=!s.querySelector("tr[data-u]:not([hidden])"))})"""

MARK = {"✅": ("y", "✓", "there"), "🟡": ("p", "◐", "partly"), "❌": ("n", "✕", "missing"), "·": ("u", "·", "not on their list")}
here = pathlib.Path(__file__).resolve().parent
text = (here / "COMPARE.md").read_text("utf-8")


def words(s):
    s = re.sub(r"\[([^\]]+)\]\([^)]+\)", r"\1", s.strip())
    return html.escape(s.replace("**", "").replace("`", ""))


def mark(s):
    letter, sign, title = MARK[s.strip()]
    return f'<td><b class="{letter}" title="{title}">{sign}</b>'


def row(name, note, first, marks):
    kind = MARK[marks[0].strip()][0]
    star = '<i>first</i>' if first and kind != "y" else ""
    small = f"<small>{words(note)}</small>" if note.strip() else ""
    return f'<tr data-u="{kind}" data-s="{int(first)}"><td>{words(name)}{star}{small}' + "".join(map(mark, marks)) + "</tr>"


counts, stars, page, phones = {"y": 0, "p": 0, "n": 0}, 0, [], ""
for part in text.split("\n## ")[1:]:
    title, _, rest = part.partition("\n")
    lines = [line.split("|")[1:-1] for line in rest.splitlines() if line.startswith("|")]
    lines = [c for c in lines if not set("".join(c)) <= set("-")]
    intro = [line for line in rest.splitlines() if line.strip() and not line.startswith("|")]
    if lines and len(lines[0]) == 8:
        rows = [row(c[1], c[6], "★" in c[0], c[2:6]) for c in lines[1:]]
        kinds = [MARK[c[2].strip()][0] for c in lines[1:]]
        for k in kinds:
            counts[k] += 1
        stars += sum("★" in c[0] and k != "y" for c, k in zip(lines[1:], kinds))
        page.append(f"<section><h2>{words(title)}<span>{kinds.count('y')} of {len(kinds)}</span></h2><table><thead><tr><th>What<th>Bone<th>Godot<th>Bevy<th>Fyrox</tr></thead><tbody>{''.join(rows)}</tbody></table></section>")
    elif title.startswith("For phone games"):
        rows = "".join(row(c[0], c[2], False, [c[1]]) for c in lines[1:])
        phones = f"<section><h2>{words(title)}</h2><p>{words(' '.join(intro))}</p><table><thead><tr><th>What<th>Bone</tr></thead><tbody>{rows}</tbody></table></section>"
    elif lines:
        head, *body = ["<tr>" + "".join(f"<{'th' if i == 0 else 'td'}>{words(x)}" for x in c) + "</tr>" for i, c in enumerate(lines)]
        page.append(f'<section class="t"><h2>{words(title)}</h2><p>{words(" ".join(intro))}</p><table>{head}{"".join(body)}</table></section>')

total = sum(counts.values())
said = [int(n) for n in re.search(r"(\d+) points: \*\*(\d+) there, (\d+) partly, (\d+) missing", text).groups()]
if said != [total, counts["y"], counts["p"], counts["n"]]:
    raise SystemExit(f"The first line of COMPARE.md says {said}, but its rows are {total}, {counts}")
out = here.parent / "out" / "compare.html"
out.parent.mkdir(exist_ok=True)
out.write_text(f"""<!doctype html><meta charset="utf-8"><meta name="viewport" content="width=device-width"><title>Bone Engine checklist</title><style>{CSS}</style><main>
<h1>Bone Engine beside its competitors</h1><p>✓ there &nbsp; ◐ partly, or built and not tried &nbsp; ✕ missing &nbsp; · not on their own list, but it may exist as an add-on.<br>A tick for us means built and seen in tests or pictures. Hardly anything was tried by hand.</p>
<div class="sum"><div><strong>{counts['y']}</strong>there</div><div><strong>{counts['p']}</strong>partly</div><div><strong>{counts['n']}</strong>missing</div><div><strong>{stars}</strong>to finish first</div></div>
<nav><button class="on" data-f="all">All</button><button data-f="gap">Missing or partly</button><button data-f="star">Do first</button><button data-f="have">We have</button></nav>
{phones}{''.join(page)}
<p style="margin-top:34px">Made from docs/COMPARE.md. Sources: Godot 4.7 list of features and manual, Bevy 0.20 examples, Fyrox book, and our own code.</p></main><script>{JS}</script>
""", "utf-8")
print(out, total, counts, "first:", stars)
