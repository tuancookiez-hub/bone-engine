"""Keeps of a KayKit character only what this example shows: trim.py IN.glb OUT.glb WEAPON,WEAPON CLIP,CLIP"""
import json, struct, sys
src, out, weapons, clips = sys.argv[1:5]; weapons, clips = weapons.split(","), clips.split(",")
b = open(src, "rb").read(); n = struct.unpack_from("<I", b, 12)[0]; g, raw = json.loads(b[20:20 + n]), b[28 + n:]
for x in g["nodes"]:
    keep = "skin" in x or x["name"] in weapons or any(x["name"].endswith(k) for k in ("_Hat", "_Helmet", "_Cape", "_Hood"))
    if "mesh" in x and not keep: del x["mesh"]
g["animations"] = [a for a in g["animations"] if a["name"] in clips]
used = sorted({x["mesh"] for x in g["nodes"] if "mesh" in x}); g["meshes"] = [g["meshes"][i] for i in used]
for x in g["nodes"]:
    if "mesh" in x: x["mesh"] = used.index(x["mesh"])
spots = [(p["attributes"], k) for m in g["meshes"] for p in m["primitives"] for k in p["attributes"]] + [(p, "indices") for m in g["meshes"] for p in m["primitives"]] + [(s, k) for a in g["animations"] for s in a["samplers"] for k in ("input", "output")] + [(s, "inverseBindMatrices") for s in g["skins"]]
need = sorted({d[k] for d, k in spots}); accs = [g["accessors"][i] for i in need]
for d, k in spots: d[k] = need.index(d[k])
bin_, views, seen = bytearray(), [], {}
def view(i):
    if i not in seen:
        v = dict(g["bufferViews"][i]); at = v.get("byteOffset", 0)
        while len(bin_) % 4: bin_.append(0)
        v["byteOffset"] = len(bin_); bin_.extend(raw[at:at + v["byteLength"]]); seen[i] = len(views); views.append(v)
    return seen[i]
for a in accs: a["bufferView"] = view(a["bufferView"])
for i in g.get("images", []): i["bufferView"] = view(i["bufferView"])
while len(bin_) % 4: bin_.append(0)
g["accessors"], g["bufferViews"], g["buffers"] = accs, views, [{"byteLength": len(bin_)}]
j = json.dumps(g, separators=(",", ":")).encode(); j += b" " * (-len(j) % 4)
open(out, "wb").write(struct.pack("<4sII", b"glTF", 2, 28 + len(j) + len(bin_)) + struct.pack("<I4s", len(j), b"JSON") + j + struct.pack("<I4s", len(bin_), b"BIN\0") + bin_)
