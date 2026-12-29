"""Gets a game ready for a phone: python phone/app.py android|iphone GAME_FOLDER
Prints the folder with everything in it: copies of the engine and of the game, and the few lines through which the phone starts it. Your own files are
not changed. phone/android.sh and phone/iphone.sh call this. Runs with the Python that Apple ships (3.9).

The game needs `pub fn play()`, and may have a file app.json; every line of it may be left out:

    { "name": "Coin Run", "id": "com.example.coinrun", "version": "1.0", "build": 1, "turn": "landscape", "deps": [], "reminders": false }

`turn` is landscape, portrait or any. `reminders` is for `g.remind` on Android (games/phone_remind.blood)."""
import html, json, pathlib, plistlib, re, shutil, sys

root = pathlib.Path(__file__).resolve().parent.parent
PROVIDE = "provide { std.sys.Host, std.tasks.PoolTasks, std.Unsafe } { provide { games.Os, games.Card, games.Audio } {"

DOOR = """/// Written by phone/app.py: where the phone comes in.
namespace door

extern service Calls { @c_symbol("game_play") fn play() -> std.ffi.CFn<fn(u64) -> u64>; }

/// The game, on a thread of its own.
@c_fn("game_play")
pub fn on_play(box: u64) -> u64 {
    %s
        %s.play()
        games.phone_ended(box)
    } }
    // What comes back when the game stopped on a fault is 0.
    1
}
"""
ANDROID = """
@export("ANativeActivity_onCreate")
pub fn start(activity: u64, saved: u64, size: u64) { provide { std.Unsafe } { provide { games.Os, Calls } { games.android_begin(activity, Calls.play().raw()) } } }

@export("uname")
pub fn system(at: u64) -> i32 { provide { std.Unsafe } { provide { games.Os } { games.android_system(at) } } }
"""
IPHONE = """
@export("game_main")
pub fn run(argc: i32, argv: u64) -> i32 { provide { std.Unsafe } { provide { games.Os, Calls } { games.iphone_begin(argc, argv, Calls.play().raw()) } } }
"""

MANIFEST = """<?xml version="1.0" encoding="utf-8"?>
<manifest xmlns:android="http://schemas.android.com/apk/res/android" package="{id}" android:versionCode="{build}" android:versionName="{version}">
  <uses-sdk android:minSdkVersion="28" android:targetSdkVersion="36"/>
  <uses-permission android:name="android.permission.VIBRATE"/>
{rights}  <uses-feature android:name="android.hardware.vulkan.version" android:version="0x400000" android:required="true"/>
  <application android:label="{name}" android:hasCode="{code}" android:extractNativeLibs="false" android:appCategory="game" android:theme="@style/Game" android:enableOnBackInvokedCallback="false">
    <activity android:name="{main}" android:exported="true" android:launchMode="singleTask" android:screenOrientation="{turn}"
        android:configChanges="orientation|screenSize|screenLayout|smallestScreenSize|uiMode|keyboard|keyboardHidden|navigation|fontScale|density|layoutDirection|locale">
      <meta-data android:name="android.app.lib_name" android:value="app"/>
      <intent-filter><action android:name="android.intent.action.MAIN"/><category android:name="android.intent.category.LAUNCHER"/></intent-filter>
    </activity>
{parts}  </application>
</manifest>
"""
# Only for games with reminders: what shows them when the game is gone, written by phone/classes.blood.
REMIND_RIGHTS = '''  <uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>
  <uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED"/>
'''
REMIND_PARTS = '''    <activity android:name="bone.Tap" android:exported="false" android:excludeFromRecents="true" android:taskAffinity="" android:theme="@android:style/Theme.NoDisplay"/>
    <receiver android:name="bone.Notes" android:exported="false">
      <intent-filter>
        <action android:name="android.intent.action.BOOT_COMPLETED"/>
        <action android:name="android.intent.action.TIME_SET"/>
        <action android:name="android.intent.action.TIMEZONE_CHANGED"/>
        <action android:name="android.intent.action.MY_PACKAGE_REPLACED"/>
      </intent-filter>
    </receiver>
'''
# The picture goes behind the hole of the camera. `g.safe` tells the game what is free.
STYLE = """<?xml version="1.0" encoding="utf-8"?>
<resources><style name="Game" parent="@android:style/Theme.NoTitleBar.Fullscreen">
  <item name="android:windowLayoutInDisplayCutoutMode">shortEdges</item>
  <item name="android:windowBackground">@android:color/black</item>
</style></resources>
"""
PLIST = """<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>CFBundleExecutable</key><string>Game</string>
<key>CFBundleIdentifier</key><string>{id}</string>
<key>CFBundleName</key><string>{name}</string>
<key>CFBundleDisplayName</key><string>{name}</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleShortVersionString</key><string>{version}</string>
<key>CFBundleVersion</key><string>{build}</string>
<key>LSRequiresIPhoneOS</key><true/>
<key>MinimumOSVersion</key><string>17.4</string>
<key>UIDeviceFamily</key><array><integer>1</integer><integer>2</integer></array>
<key>UIRequiredDeviceCapabilities</key><array><string>metal</string></array>
<key>UILaunchScreen</key><dict/>
<key>ITSAppUsesNonExemptEncryption</key><false/>
<key>LSApplicationCategoryType</key><string>public.app-category.games</string>
<key>UIUserInterfaceStyle</key><string>Dark</string>
<key>UIStatusBarHidden</key><true/>
<key>UIRequiresFullScreen</key><true/>
<key>UISupportedInterfaceOrientations</key><array>{turns}</array>
<key>UIApplicationSceneManifest</key><dict>
<key>UIApplicationSupportsMultipleScenes</key><false/>
<key>UISceneConfigurations</key><dict><key>UIWindowSceneSessionRoleApplication</key><array><dict>
<key>UISceneConfigurationName</key><string>Default</string>
<key>UISceneDelegateClassName</key><string>BoneGameScene</string>
</dict></array></dict></dict>
</dict></plist>
"""
# Apple asks why an app looks at the clock of the phone and at the dates of files: for the game's own time, and for its own files. Nothing is collected or sent.
PRIVACY = """<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>NSPrivacyTracking</key><false/>
<key>NSPrivacyTrackingDomains</key><array/>
<key>NSPrivacyCollectedDataTypes</key><array/>
<key>NSPrivacyAccessedAPITypes</key><array>
<dict><key>NSPrivacyAccessedAPIType</key><string>NSPrivacyAccessedAPICategorySystemBootTime</string><key>NSPrivacyAccessedAPITypeReasons</key><array><string>35F9.1</string></array></dict>
<dict><key>NSPrivacyAccessedAPIType</key><string>NSPrivacyAccessedAPICategoryFileTimestamp</string><key>NSPrivacyAccessedAPITypeReasons</key><array><string>C617.1</string></array></dict>
</array></dict></plist>
"""


def write(path, text):
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_bytes(text.encode())


def copy(source, to):
    """Only what is needed to build. A game's tools and pictures stay where they are."""
    for file in source.rglob("*.blood"):
        inside = file.relative_to(source)
        if not file.name.endswith("_tests.blood") and not any(p.startswith(".") or p in ("out", "build", "target") for p in inside.parts):
            write(to / inside, file.read_bytes().decode().replace("\r\n", "\n"))


def mark(engine):
    """This copy of the engine is for a phone. Blood itself counts the iPhone as a Mac and Android as Linux."""
    file = engine / "phone_mark.blood"
    write(file, file.read_bytes().decode().replace("PHONE_APP: bool = false", "PHONE_APP: bool = true"))


def called(game):
    """The game's package, and the namespace that `play` is in."""
    if not (game / "package.blood").is_file():
        sys.exit(f"{game} has no package.blood")
    package = (game / "package.blood").read_text("utf-8")
    name = re.search(r'name: "([^"]+)"', package).group(1)
    entry = re.search(r'entry: "([^"]+)\.\w+"', package)
    space = entry.group(1) if entry else name
    code = "\n".join(f.read_text("utf-8") for f in game.glob("*.blood"))
    if not re.search(r"^pub fn (?:\w+\.)*play\(\)", code, re.M):
        sys.exit("A game for phones needs `pub fn play() needs { games.Machine }` with its loop in it, which `main` calls too. See phone/README.md.")
    return name, space


def beside(package):
    """From here the engine is the folder beside."""
    text = package.read_bytes().decode()
    write(package, re.sub(r'(name: "games", source: \.Path \{ path: ")[^"]*', r"\1../games", text))


def kits(package, base, to, found):
    """Brings along the kits that a package names as folders, and theirs, each beside the engine under its own name."""
    text = package.read_bytes().decode()
    for name, path in re.findall(r'name: "([^"]+)", source: \.Path \{ path: "([^"]+)" \}', text):
        if name == "games":
            continue
        if name in ("game", "door"):
            sys.exit(f"a kit cannot be called {name}")
        text = text.replace(f'"{path}"', f'"../{name}"')
        if name not in found:
            home = (base / path).resolve()
            if not (home / "package.blood").is_file():
                sys.exit(f"{package}: there is no kit in {home}")
            found[name] = home
            copy(home, to / name)
            kits(to / name / "package.blood", home, to, found)
    write(package, text)
    beside(package)


def ready(kind, game):
    name, space = called(game)
    about = {"name": game.name[:1].upper() + game.name[1:], "id": "com.example." + re.sub(r"\W", "", name.replace("_", "")), "version": "1.0", "build": 1, "turn": "landscape"}
    if (game / "app.json").is_file():
        about.update(json.loads((game / "app.json").read_text("utf-8")))
    if not re.fullmatch(r"[A-Za-z][\w]*(\.[A-Za-z][\w]*)+", about["id"]):
        sys.exit(f"app.json: the id {about['id']} should look like com.example.coinrun")
    if about["turn"] not in ("landscape", "portrait", "any"):
        sys.exit("app.json: turn is landscape, portrait or any")

    to = root / "out/phone" / f"{game.name}-{kind}"
    shutil.rmtree(to, ignore_errors=True)
    copy(root / "games", to / "games")
    mark(to / "games")
    copy(game, to / "game")
    if kind == "android":
        # Android's own library, which Blood does not link by itself.
        engine = (to / "games/package.blood").read_bytes().decode()
        write(to / "games/package.blood", engine.replace("        windows: Link {", '        common: Link { libs: ["android"] }\n        windows: Link {'))
    found = {}
    kits(to / "game/package.blood", game, to, found)
    # What a kit needs besides Blood stands in its kit.json: see phone/README.md.
    needs = [(home, json.loads((home / "kit.json").read_text("utf-8"))) for home in found.values() if (home / "kit.json").is_file()]
    members = ", ".join(f'"{m}"' for m in ["games", *found, "game", "door"])
    write(to / "workspace.blood", f"Workspace {{ members: [{members}] }}\n")
    names = '"ANativeActivity_onCreate", "uname"' if kind == "android" else '"game_main"'
    write(to / "door/package.blood", 'Package {\n    name: "door"\n    version: "0.1.0"\n    ffi: Ffi { symbols: ["game_play", ' + names + "] }\n    deps: [\n"
          '        Dep { name: "games", source: .Path { path: "../games" }, allow_ffi: true }\n'
          '        Dep { name: "' + name + '", source: .Path { path: "../game" }, allow_ffi: true, caps: [.Fs, .Stdio, .Env] }\n    ]\n}\n')
    write(to / "door/door.blood", DOOR % (PROVIDE, space) + (ANDROID if kind == "android" else IPHONE))

    facts = {k: html.escape(str(about[k])) for k in ("name", "id", "version", "build")}
    if kind == "android":
        turn = {"landscape": "sensorLandscape", "portrait": "sensorPortrait", "any": "fullSensor"}[about["turn"]]
        remind = bool(about.get("reminders"))
        classes = sorted({c for _, n in needs for c in n.get("classes", [])} | ({"reminders"} if remind else set()))
        rights = "".join(f'  <uses-permission android:name="{html.escape(r)}"/>\n' for r in sorted({r for _, n in needs for r in n.get("permissions", [])}))
        facts.update(code="true" if classes else "false", main="bone.Main" if classes else "android.app.NativeActivity", rights=rights + (REMIND_RIGHTS if remind else ""), parts=REMIND_PARTS if remind else "")
        # Numbers and names that a kit wants from app.json. As texts of the app, because Android would round a long number.
        wants = sorted({(n_, key) for _, n in needs for n_, key in n.get("facts", {}).items()})
        for _, key in wants:
            if not str(about.get(key, "")).strip():
                sys.exit(f'app.json: a kit of this game needs "{key}". The first lines of the kit say what that is.')
        facts["parts"] += "".join(f'    <meta-data android:name="{html.escape(n_)}" android:value="@string/{key}"/>\n' for n_, key in wants)
        texts = "".join(f'<string name="{key}" translatable="false">{html.escape(str(about[key]))}</string>\n' for key in sorted({k for _, k in wants}))
        write(to / "res/values/facts.xml", f'<?xml version="1.0" encoding="utf-8"?>\n<resources>\n{texts}</resources>\n')
        # For android.sh, one line each: the classes to write, the folders with lists of libraries, the id.
        write(to / "needs.txt", " ".join(classes) + "\n" + ",".join((home / n["libs"]).as_posix() for home, n in needs if n.get("libs")) + "\n" + about["id"] + "\n")
        write(to / "AndroidManifest.xml", MANIFEST.format(turn=turn, **facts))
        write(to / "res/values/style.xml", STYLE)
    else:
        turns = {"landscape": ["LandscapeLeft", "LandscapeRight"], "portrait": ["Portrait", "PortraitUpsideDown"]}
        turns["any"] = turns["portrait"] + turns["landscape"]
        write(to / "Info.plist", PLIST.format(turns="".join(f"<string>UIInterfaceOrientation{t}</string>" for t in turns[about["turn"]]), **facts))
        write(to / "PrivacyInfo.xcprivacy", PRIVACY)
        write(to / "frameworks.txt", "".join(f"-framework {f}\n" for f in sorted({f for _, n in needs for f in n.get("frameworks", [])})))
        # What the app must be signed with. The app at Apple has to have the same switched on.
        rights = {k: v for _, n in needs for k, v in n.get("rights", {}).items()}
        write(to / "rights.plist", plistlib.dumps(rights).decode() if rights else "")
    return to


if __name__ == "__main__":
    if len(sys.argv) != 3 or sys.argv[1] not in ("android", "iphone"):
        sys.exit(__doc__)
    print(ready(sys.argv[1], pathlib.Path(sys.argv[2]).resolve()).as_posix())
