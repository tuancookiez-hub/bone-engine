"""Turns the shaders into text for Apple's Metal in ../shaders_metal.blood: python build_metal.py
Needs glslc and spirv-cross of the Vulkan SDK, only when a shader changes. The list of programs is that of build.py.

What the text calls things: Metal has one row of buffers, one of images and one of samplers, where Vulkan has sets. Set 0 begins at 0, set 1 at 4 and set 2 at 15.
The few numbers of `push_constant` are buffer 30. `metal_slot` in metal_make.blood says the same."""
import ast, json, pathlib, re, struct, subprocess, tempfile

here = pathlib.Path(__file__).parent
PUSH = "30"
SETS = {0: 0, 1: 4, 2: 15}


def run(*words):
    return subprocess.run([str(w) for w in words], check=True, stdout=subprocess.PIPE).stdout


def one_row(file):
    """Gives everything a number of its own across all sets, right in the compiled program."""
    code = list(struct.unpack(f"<{file.stat().st_size // 4}I", file.read_bytes()))
    sets, places, at = {}, {}, 5
    while at < len(code):
        long, what = code[at] >> 16, code[at] & 0xffff
        if what == 71 and code[at + 2] == 34:
            sets[code[at + 1]] = code[at + 3]
        if what == 71 and code[at + 2] == 33:
            places[code[at + 1]] = at + 3
        at += long
    for thing, place in places.items():
        code[place] += SETS[sets.get(thing, 0)]
    file.write_bytes(struct.pack(f"<{len(code)}I", *code))


def metal(name, file, on, folder, source=None, glslc="glslc"):
    """`source` is a file from somewhere else, for programs of games (own.py), and `on` may hold any words for glslc then."""
    stage = "vert" if file.endswith(".vert") else "frag"
    code = folder / (name + ".spv")
    # Not made smaller here, so that the names stay. Metal does that by itself when the game starts.
    run(glslc, "-O0", "--target-env=vulkan1.0", *(on if source else ["-D" + w for w in on]), source or here / file, "-o", code)
    one_row(code)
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
    head = re.search(r"^(?:vertex|fragment) .*$", text, re.M).group(0)
    used = re.findall(r"\[\[(?:buffer|texture|sampler)\(\d+\)\]\]", head)
    assert len(used) == len(set(used)), f"{file}: two things have the same number: {used}"
    assert '"#' not in text
    return re.sub(r"\n{2,}", "\n", text).strip()


def main():
    # The list as it stands in build.py: name, file, and words that switch parts of it on.
    text = (here / "build.py").read_text("utf-8")
    listed = [ast.literal_eval(x) for x in re.findall(r'\("[A-Z][A-Z0-9_]*", "[\w.]+\.(?:vert|frag)"(?:, "\w+")*\)', text)]
    assert len(listed) == text.count('.vert")') + text.count('.frag"'), "a line of the list was not understood"
    camel = lambda n: "".join(w.capitalize() for w in n.split("_"))
    out = ["// Written by shaders/build_metal.py from shaders/*.vert and *.frag: the same programs as in shaders.blood, as Apple's Metal wants them.", "namespace games", ""]
    with tempfile.TemporaryDirectory() as folder:
        for name, file, *on in listed:
            out += [f'pub const {name}_METAL: str = r#"{metal(name, file, on, pathlib.Path(folder))}', '"#', ""]
    out += ["priv fn shader_metal(s: Shader) -> str {", "    match s {", '        .Nothing => ""']
    out += [f"        .{camel(name)} => {name}_METAL" for name, *_ in listed] + ["    }", "}", ""]
    (here.parent / "shaders_metal.blood").write_bytes("\n".join(out).encode())
    print(len(listed), "shaders in shaders_metal.blood")


if __name__ == "__main__":
    main()
