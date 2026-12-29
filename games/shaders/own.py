"""Makes a program of a game ready for the card:  python own.py water.surf water.spv
It writes water.metal beside it, for the iPhone and the Mac. Both belong into `assets`; the game only names water.spv.
Needs glslc and spirv-cross of the Vulkan SDK. The variable GLSLC may name another glslc.

A `.surf` file is the surface of things in 3D. The engine fills `s` as usual, the file changes it, and the engine does light, shadows and haze:

    void surface(inout Surface s) {
        float w = sin(s.place.x * 3.0 + seconds * 2.0) * a;             // `a` and `b` are own_a and own_b of the paint
        s.normal = normalize(s.normal + vec3(w, 0.0, 0.0));
        s.colour = mix(s.colour, vec3(0.1, 0.4, 0.6), b);
        s.glow = vec3(0.0);                                             // also: solid, rough, metal, at (on the picture), eye
    }

A `.pict` file is for pictures in 2D. What it gives back has its colour multiplied by how solid it is, as `texture(sheet, ...)` has:

    vec4 picture(vec2 at, vec4 tint) {
        at.x += sin(at.y * 20.0 + seconds * 3.0) * mine.x;              // `mine` are the four numbers of g.with
        return texture(sheet, at) * tint;
    }
"""
import os, pathlib, subprocess, sys, tempfile

PICTURE = """#version 450
layout(set = 0, binding = 0) uniform sampler2D sheet;
layout(push_constant) uniform Mine { layout(offset = 32) vec4 mine; float seconds; };
layout(location = 0) in vec2 at_;
layout(location = 1) in vec4 tint_;
layout(location = 0) out vec4 dot_;
#line 1
%s
void main() { dot_ = picture(at_, tint_); }
"""

here = pathlib.Path(__file__).resolve().parent
if len(sys.argv) != 3:
    sys.exit(__doc__)
source, to = pathlib.Path(sys.argv[1]).resolve(), pathlib.Path(sys.argv[2])
glslc = os.environ.get("GLSLC", "glslc")
if source.suffix not in (".surf", ".pict"):
    sys.exit("The file has to end with .surf or .pict")
with tempfile.TemporaryDirectory() as folder:
    folder = pathlib.Path(folder)
    text = source.read_text(encoding="utf-8")
    if source.suffix == ".surf":
        (folder / "own_surface.glsl").write_text(f'#line 1 "{source.name}"\n' + text, encoding="utf-8")
        whole, words = here / "solid.frag", ["-DOWN", "-I", str(folder)]
    else:
        whole, words = folder / "own_picture.frag", []
        whole.write_text(PICTURE % text, encoding="utf-8")
    done = subprocess.run([glslc, "-O", "--target-env=vulkan1.0", *words, str(whole), "-o", str(to)])
    if done.returncode:
        sys.exit(done.returncode)
    # For the iPhone and the Mac, beside it.
    import build_metal
    to.with_suffix(".metal").write_bytes(build_metal.metal("own", "own.frag", words, folder, whole, glslc).encode())
