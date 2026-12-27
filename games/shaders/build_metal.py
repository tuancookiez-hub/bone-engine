"""Turns the shaders into text for the iPhone in ../shaders_metal.blood: python build_metal.py
Needs glslc and spirv-cross of the Vulkan SDK, only when a shader changes.

What the text calls things: buffers, textures and samplers have the number that `binding` gives them in GLSL. The few numbers of `push_constant` are buffer 30."""
import json, pathlib, re, subprocess, tempfile

here = pathlib.Path(__file__).parent
PUSH = "30"


def run(*words):
    return subprocess.run([str(w) for w in words], check=True, stdout=subprocess.PIPE).stdout


def metal(name, file, folder):
    stage = "vert" if file.endswith(".vert") else "frag"
    code = folder / (name + ".spv")
    # Not made smaller here, so that the names stay. Metal does that by itself when the game starts.
    run("glslc", "-O0", "--target-env=vulkan1.0", here / file, "-o", code)
    words = ["spirv-cross", code, "--msl", "--msl-ios", "--msl-version", "20300", "--msl-decoration-binding", "--rename-entry-point", "main", "shader", stage]
    # Metal has y the other way round.
    if stage == "vert":
        words.append("--flip-vert-y")
    text = run(*words).decode().replace("\r\n", "\n")
    # The numbers of `push_constant` have no binding in GLSL.
    facts = json.loads(run("spirv-cross", code, "--reflect"))
    for push in facts.get("push_constants", []):
        kind = facts["types"][push["type"]]["name"]
        text, n = re.subn(r"(constant " + kind + r"& \w+) \[\[buffer\(\d+\)\]\]", r"\1 [[buffer(" + PUSH + ")]]", text)
        assert n == 1, (name, kind)
    # GLSL counts bindings for each set, Metal has only one row of each kind.
    head = re.search(r"^(?:vertex|fragment) .*$", text, re.M).group(0)
    used = re.findall(r"\[\[(?:buffer|texture|sampler)\(\d+\)\]\]", head)
    assert len(used) == len(set(used)), f"{file}: two things have the same binding in different sets: {used}"
    assert '"#' not in text
    return re.sub(r"\n{2,}", "\n", text).strip()


# Pictures and shapes come from the list of build.py. Solid things have plainer programs of their own here, until Metal can do all that `solid.*` asks for.
wanted = ("PICTURE_CORNERS", "PICTURE_DOTS", "SHAPE_CORNERS", "SHAPE_DOTS")
listed = [x for x in re.findall(r'\("([A-Z][A-Z0-9_]*)", "([\w.]+\.(?:vert|frag))"', (here / "build.py").read_text("utf-8")) if x[0] in wanted]
assert len(listed) == len(wanted)
listed += [("SOLID_CORNERS", "phone_solid.vert"), ("SOLID_DOTS", "phone_solid.frag"), ("SHADE_CORNERS", "phone_shade.vert")]
out = ["// Written by shaders/build_metal.py from shaders/*.vert and *.frag: the same programs as in shaders.blood, as Apple's Metal wants them.", "namespace games", ""]
with tempfile.TemporaryDirectory() as folder:
    for name, file in listed:
        out += [f'pub const {name}_METAL: str = r#"{metal(name, file, pathlib.Path(folder))}', '"#', ""]
(here.parent / "shaders_metal.blood").write_bytes("\n".join(out).encode())
print(len(listed), "shaders in shaders_metal.blood")
