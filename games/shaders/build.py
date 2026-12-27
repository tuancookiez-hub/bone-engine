"""Turns the shaders into numbers in ../shaders.blood: python build.py. Needs glslc of the Vulkan SDK, only when a shader changes."""
import pathlib, struct, subprocess
here = pathlib.Path(__file__).parent
out = ["// Written by shaders/build.py from shaders/*.vert and *.frag: programs for the graphics card.", "namespace games", ""]
for name, file in (("PICTURE_CORNERS", "picture.vert"), ("PICTURE_DOTS", "picture.frag"), ("SHAPE_CORNERS", "shape.vert"), ("SHAPE_DOTS", "shape.frag"),
                   ("SOLID_CORNERS", "solid.vert"), ("SOLID_DOTS", "solid.frag"), ("SHADE_CORNERS", "shade.vert"),
                   ("SKIN_CORNERS", "skin.vert"), ("SKIN_SHADE_CORNERS", "skin_shade.vert")):
    code = subprocess.run(["glslc", "-O", "--target-env=vulkan1.0", str(here / file), "-o", "-"], check=True, stdout=subprocess.PIPE).stdout
    words = struct.unpack(f"<{len(code) // 4}I", code)
    out.append(f"pub const {name}: [u32; {len(words)}] = [")
    out += ["    " + ", ".join(f"0x{w:08x}" for w in words[i:i + 12]) + "," for i in range(0, len(words), 12)]
    out += ["]", ""]
(here.parent / "shaders.blood").write_text("\n".join(out), encoding="utf-8", newline="\n")
print("shaders.blood written")
