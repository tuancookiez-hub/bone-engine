"""The Java libraries that kits need on Android, such as Google's shop. phone/android.sh calls this, and only for games with such a kit. The libraries are zip files from Google's and
Maven's shops: they are only read here, nothing in them is run. Taken from Bone Native (tools/libs/pack.py), which has the same owner and licence.

    libs.py open KIT_FOLDERS STORE OUT MANIFEST APP_ID    fetches and checks them, takes them apart into OUT, merges what they need into MANIFEST
    libs.py names OUT                                     writes the classes with the numbers of all resources, OUT/names.jar, from OUT/R.txt
    libs.py put OUT APK                                   puts the finished code into the folder APK as classes2.dex and so on"""
import concurrent.futures, hashlib, io, json, pathlib, plistlib, re, shutil, struct, sys, time, urllib.error, urllib.request, zipfile
import xml.etree.ElementTree as xml

ANDROID = "http://schemas.android.com/apk/res/android"
NAME = f"{{{ANDROID}}}name"
# These would start with every app to install a profile of its speed. Ours has none.
SILENT = ("profileinstaller-", "startup-runtime-")


def ask(url):
    """The shops refuse many questions in a row (429) and sometimes have a bad moment, even with a 404 for a file that is there. Then it is worth
    waiting."""
    for turn in range(8):
        try:
            with urllib.request.urlopen(url, timeout=120) as answer:
                return answer.read()
        except (urllib.error.URLError, TimeoutError, ConnectionError) as error:
            code = getattr(error, "code", 0)
            if turn == 7 or code == 404 and turn == 3 or code and code not in (404, 429) and code < 500:
                sys.exit(f"{url} did not come: {error}. Try again later; what has come is kept.")
            after = str(getattr(error, "headers", None) and error.headers.get("Retry-After") or "")
            time.sleep(min(int(after) if after.isdigit() else 2 ** (turn + 1), 90))


def fetch(wanted, url, store):
    """One library, from the store or from its shop. Its folder is its checksum, so that another version is another file."""
    file = store / wanted / url.rsplit("/", 1)[1]
    if file.is_file() and hashlib.sha256(file.read_bytes()).hexdigest() == wanted:
        return file
    data = ask(url)
    if hashlib.sha256(data).hexdigest() != wanted:
        sys.exit(f"{url} is not the file that lock.txt names. Nothing was built.")
    file.parent.mkdir(parents=True, exist_ok=True)
    part = file.with_suffix(".part")
    part.write_bytes(data)
    part.replace(file)
    return file


def inside(folder, name):
    """Where an entry of a zip file goes. It must not leave the folder."""
    path = (folder / name).resolve()
    if not path.is_relative_to(folder.resolve()):
        sys.exit(f"a library wants to write to {name}")
    path.parent.mkdir(parents=True, exist_ok=True)
    return path


def merge(into, more):
    """Adds what `into` does not have yet. The same thing, by its tag and name, gets the children of both."""
    for child in more:
        same = [c for c in into if c.tag == child.tag and c.get(NAME) == child.get(NAME) and (c.get(NAME) or child.tag in ("queries", "application"))]
        if same:
            merge(same[0], child)
        elif child.tag == "application":
            sys.exit("the app's manifest has no application")
        else:
            into.append(child)


def manifest(text, app_id):
    root = xml.fromstring(text.replace("${applicationId}", app_id))
    for node in list(root.iter()):
        for key in [k for k in node.attrib if k.startswith("{http://schemas.android.com/tools}")]:
            del node.attrib[key]
    for child in [c for c in root if c.tag == "uses-sdk"]:
        root.remove(child)
    return root


def open_all(kits, store, out, manifest_file, app_id):
    """`kits` are folders with a lock.txt and a keep.pro, with a comma between them. Two kits may need the same file, but not two versions of it."""
    folders, store, out, manifest_file = [pathlib.Path(k) for k in kits.split(",")], pathlib.Path(store), pathlib.Path(out), pathlib.Path(manifest_file)
    lines, who = {}, {}
    for folder in folders:
        for line in (folder / "lock.txt").read_text("utf-8").splitlines():
            if not line or line[0] == "#":
                continue
            wanted, url = line.split()
            thing = url.rsplit("/", 2)[0]
            if lines.setdefault(thing, (wanted, url))[0] != wanted:
                sys.exit(f"{folder} and {who[thing]} need two versions of {thing.rsplit('/', 1)[1]}")
            who.setdefault(thing, folder)
    with concurrent.futures.ThreadPoolExecutor(3) as pool:
        files = list(pool.map(lambda n: fetch(*n, store), lines.values()))
    shutil.rmtree(out, ignore_errors=True)
    (out / "jars").mkdir(parents=True)
    (out / "res").mkdir()
    xml.register_namespace("android", ANDROID)
    whole = xml.fromstring(manifest_file.read_text("utf-8"))
    rules = [(folder / "keep.pro").read_text("utf-8") for folder in folders]
    names = []
    for file in files:
        if file.suffix == ".jar":
            shutil.copyfile(file, out / "jars" / file.name)
            continue
        with zipfile.ZipFile(file) as pack:
            entries = [n for n in pack.namelist() if not n.endswith("/")]
            for n in entries:
                if n == "classes.jar" or re.fullmatch(r"libs/[^/]+\.jar", n):
                    (out / "jars" / f"{file.stem}-{pathlib.PurePosixPath(n).name}").write_bytes(pack.read(n))
                elif n.startswith("res/"):
                    inside(out / "res", f"{file.stem}/{n[4:]}").write_bytes(pack.read(n))
                elif n.startswith(("jni/arm64-v8a/", "jni/x86_64/")):
                    inside(out / "lib", n[4:]).write_bytes(pack.read(n))
                elif n == "proguard.txt":
                    rules.append(f"# {file.name}\n" + pack.read(n).decode("utf-8"))
            text = pack.read("AndroidManifest.xml").decode("utf-8")
            about = manifest(text, app_id)
            if "R.txt" in entries:
                names.append([about.get("package"), pack.read("R.txt").decode("utf-8")])
            if not file.name.startswith(SILENT):
                merge(whole, about)
    # The template of the app and its features may name a permission twice.
    seen = set()
    for child in [c for c in whole if c.tag == "uses-permission"]:
        if child.get(NAME) in seen:
            whole.remove(child)
        seen.add(child.get(NAME))
    (out / "rules.pro").write_text("\n".join(rules), "utf-8")
    (out / "names.json").write_text(json.dumps(names), "utf-8")
    manifest_file.write_bytes(xml.tostring(whole, "utf-8", xml_declaration=True))
    print(f"{len(files)} libraries for {', '.join(f.parent.name for f in folders)}")


class Pool:
    """The numbered list of texts and numbers that a class file of Java begins with."""

    def __init__(self):
        self.items, self.seen = [], {}

    def add(self, data):
        if data not in self.seen:
            self.items.append(data)
            self.seen[data] = len(self.items)
        return self.seen[data]

    def text(self, s):
        b = s.encode()
        return self.add(b"\x01" + struct.pack(">H", len(b)) + b)

    def klass(self, s):
        return self.add(b"\x07" + struct.pack(">H", self.text(s)))

    def number(self, n):
        return self.add(b"\x03" + struct.pack(">I", n))

    def field(self, klass, name, kind):
        both = self.add(b"\x0c" + struct.pack(">HH", self.text(name), self.text(kind)))
        return self.add(b"\x09" + struct.pack(">HH", self.klass(klass), both))


def name_class(klass, numbers, lists):
    """A class such as com.google.android.gms.common.R.string: `public static final int NAME = NUMBER`, and lists of numbers."""
    p = Pool()
    me, above, value, code = p.klass(klass), p.klass("java/lang/Object"), p.text("ConstantValue"), p.text("Code")
    fields = [struct.pack(">HHHHHIH", 0x19, p.text(n), p.text("I"), 1, value, 2, p.number(v)) for n, v in numbers]
    steps = b""
    for n, items in lists:
        fields.append(struct.pack(">HHHH", 0x19, p.text(n), p.text("[I"), 0))
        steps += b"\x11" + struct.pack(">H", len(items)) + b"\xbc\x0a"
        for i, v in enumerate(items):
            steps += b"\x59\x11" + struct.pack(">H", i) + b"\x13" + struct.pack(">H", p.number(v & 0xFFFFFFFF)) + b"\x4f"
        steps += b"\xb3" + struct.pack(">H", p.field(klass, n, "[I"))
    methods = b""
    if lists:
        steps += b"\xb1"
        body = struct.pack(">HHI", 4, 0, len(steps)) + steps + struct.pack(">HH", 0, 0)
        methods = struct.pack(">HHHHHI", 8, p.text("<clinit>"), p.text("()V"), 1, code, len(body)) + body
    return b"".join([struct.pack(">IHHH", 0xCAFEBABE, 0, 50, len(p.items) + 1), *p.items, struct.pack(">HHHHH", 0x11, me, above, 0, len(fields)), *fields,
                     struct.pack(">H", 1 if lists else 0), methods, struct.pack(">H", 0)])


def read_names(text):
    """The lines of an R.txt: `int string app_name 0x7f01` and `int[] styleable Box { 0x01, 0x02 }`."""
    for line in text.splitlines():
        found = re.match(r"(int|int\[\]) (\w+) (\S+) (.+)", line)
        if found:
            many, kind, name, value = found.groups()
            yield many != "int", kind, name, [int(v, 0) for v in re.findall(r"-?0x[0-9a-fA-F]+|-?\d+", value)]


def write_names(out):
    out = pathlib.Path(out)
    final = {(many, kind, name): value for many, kind, name, value in read_names((out / "R.txt").read_text("utf-8"))}
    with zipfile.ZipFile(out / "names.jar", "w") as jar:
        for package, text in json.loads((out / "names.json").read_text("utf-8")):
            kinds = {}
            for many, kind, name, _ in read_names(text):
                value = final.get((many, kind, name))
                if value is not None:
                    kinds.setdefault(kind, ([], []))[many].append((name, value if many else value[0] & 0xFFFFFFFF))
            for kind, (numbers, lists) in kinds.items():
                klass = f"{package.replace('.', '/')}/R${kind}"
                jar.writestr(f"{klass}.class", name_class(klass, numbers, lists))
    # What the program that makes the dex files reads, one word on each line.
    (out / "inputs.txt").write_text("\n".join(p.as_posix() for p in [*sorted((out / "jars").glob("*.jar")), out / "names.jar"]), "utf-8")


def put(out, apk):
    out, apk = pathlib.Path(out), pathlib.Path(apk)
    with zipfile.ZipFile(out / "code.zip") as pack:
        for n in pack.namelist():
            found = re.fullmatch(r"classes(\d*)\.dex", n)
            if found:
                (apk / f"classes{int(found[1] or 1) + 1}.dex").write_bytes(pack.read(n))
            elif n.startswith("META-INF/services/") and not n.endswith("/"):
                inside(apk, n).write_bytes(pack.read(n))
    # Only for the processors that the app itself is built for.
    for abi in (apk / "lib").iterdir():
        for file in (out / "lib" / abi.name).glob("*.so"):
            shutil.copyfile(file, abi / file.name)


{"open": open_all, "names": write_names, "put": put}[sys.argv[1]](*sys.argv[2:])
