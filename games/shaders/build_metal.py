"""Turns the shaders into text for the iPhone in ../shaders_metal.blood: python build_metal.py. Takes the list of build.py, so a new shader needs no line here.
Needs glslc and spirv-cross of the Vulkan SDK, only when a shader changes.

What the text calls things: buffers, textures and samplers have the number that `binding` gives them in GLSL. The few numbers of `push_constant` are buffer 30."""
import pathlib, re, subprocess, tempfile

here = pathlib.Path(__file__).parent
PUSH = "30"


def run(*words):
    return subprocess.run([str(w) for w in words], check=True, stdout=subprocess.PIPE).stdout


def metal(name, file, folder):
    stage = "vert" if file.endswith(".vert") else "frag"
    code = folder / (name + ".spv")
    run("glslc", "-O", "--target-env=vulkan1.0", here / file, "-o", code)
    words = ["spirv-cross", code, "--msl", "--msl-ios", "--msl-version", "20300", "--msl-decoration-binding", "--rename-entry-point", "main", "shader", stage]
    # In a push constant block neither set nor binding are given: spirv-cross calls that set -1, binding 0.
    words += ["--msl-resource-binding", stage, "4294967295", "0", PUSH, "0", "0"]
    # Metal has y the other way round.
    if stage == "vert":
        words.append("--flip-vert-y")
    text = run(*words).decode().replace("\r\n", "\n")
    assert '"#' not in text
    return re.sub(r"\n{2,}", "\n", text).strip()


listed = re.findall(r'\("([A-Z][A-Z0-9_]*)", "([\w.]+\.(?:vert|frag))"\)', (here / "build.py").read_text("utf-8"))
assert listed
out = ["// Written by shaders/build_metal.py from shaders/*.vert and *.frag: the same programs as in shaders.blood, as Apple's Metal wants them.", "namespace games", ""]
with tempfile.TemporaryDirectory() as folder:
    for name, file in listed:
        out += [f'pub const {name}_METAL: str = r#"{metal(name, file, pathlib.Path(folder))}', '"#', ""]
(here.parent / "shaders_metal.blood").write_bytes("\n".join(out).encode())
print(len(listed), "shaders in shaders_metal.blood")
