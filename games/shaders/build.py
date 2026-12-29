"""Turns the shaders into numbers in ../shaders.blood: python build.py. Needs glslc of the Vulkan SDK, only when a shader changes."""
import pathlib, struct, subprocess
here = pathlib.Path(__file__).parent
out = ["// Written by shaders/build.py from shaders/*.vert and *.frag: programs for the graphics card.", "namespace games", ""]
# Name, file, and words that switch parts of it on.
for name, file, *on in (
    ("PICTURE_CORNERS", "picture.vert"), ("PICTURE_DOTS", "picture.frag"), ("SHAPE_CORNERS", "shape.vert"), ("SHAPE_DOTS", "shape.frag"),
    ("SOLID_CORNERS", "solid.vert"), ("SOLID_DOTS", "solid.frag"), ("SOLID_CUT_DOTS", "solid.frag", "CUT"), ("SOLID_BENDS_DOTS", "solid.frag", "BENDS"),
    ("SHADE_CORNERS", "shade.vert"), ("CUT_DOTS", "cut.frag"),
    ("SKIN_CORNERS", "skin.vert"), ("SKIN_SHADE_CORNERS", "skin_shade.vert"),
    ("LINE_CORNERS", "line.vert"), ("LINE_DOTS", "line.frag"),
    ("FULL_CORNERS", "full.vert"), ("FAR_DOTS", "far.frag"), ("CORNER_DOTS", "corner.frag"), ("CORNER_SOFT_DOTS", "corner_soft.frag"),
    ("GLOW_DOWN_DOTS", "glow_down.frag"), ("GLOW_UP_DOTS", "glow_up.frag"), ("FINISH_DOTS", "finish.frag"), ("AFTER_DOTS", "after.frag"), ("COPY_DOTS", "copy.frag"),
    ("FLECK_CORNERS", "fleck.vert"), ("SEA_CORNERS", "sea.vert"), ("SHARP_DOTS", "sharp.frag"), ("FLECK_DOTS", "fleck.frag"),
    ("DECAL_CORNERS", "decal.vert"), ("DECAL_DOTS", "decal.frag"), ("SKY_DOTS", "sky.frag"), ("SKY_GLOBE_DOTS", "sky.frag", "GLOBE"), ("SKY_SOFT_DOTS", "sky_soft.frag"),
):
    code = subprocess.run(["glslc", "-O", "--target-env=vulkan1.0", *("-D" + w for w in on), str(here / file), "-o", "-"], check=True, stdout=subprocess.PIPE).stdout
    words = struct.unpack(f"<{len(code) // 4}I", code)
    out.append(f"pub const {name}: [u32; {len(words)}] = [")
    out += ["    " + ", ".join(f"0x{w:08x}" for w in words[i:i + 12]) + "," for i in range(0, len(words), 12)]
    out += ["]", ""]
# Every program under one name, whatever the card speaks. Its other half, for Metal, is written by build_metal.py.
found = [line.split()[2][:-1] for line in out if line.startswith("pub const ")]
camel = lambda n: "".join(w.capitalize() for w in n.split("_"))
out += ["/// A program for the card; `.Nothing` where none is wanted.", "@derive(Copy)", "enum Shader { Nothing, " + ", ".join(map(camel, found)) + " }", "",
        "priv fn shader_vulkan(mut p: Painter, s: Shader) -> u64 needs { Card, std.Unsafe } {", "    match s {", "        .Nothing => 0"]
out += [f"        .{camel(n)} => solid_shader(mut p, {n})" for n in found] + ["    }", "}", ""]
(here.parent / "shaders.blood").write_text("\n".join(out), encoding="utf-8", newline="\n")
print("shaders.blood written")
