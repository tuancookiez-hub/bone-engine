"""Makes a game for the browser: python web/app.py GAME_FOLDER
Prints the folder with everything to build it: copies of the engine and of the game, and the few lines through which the browser starts it. web/build.ps1 and web/build.sh
call this and build. The game needs `pub fn play()`, as for phones."""
import html, json, pathlib, shutil, sys

root = pathlib.Path(__file__).resolve().parent.parent
sys.path.insert(0, str(root / "phone"))
import app as phone

DOOR = """/// Written by web/app.py: where the browser comes in.
namespace door

@export("game_main")
pub fn run() -> i32 {
    %s
        let box = games.web_begin()
        %s.play()
        games.phone_ended(box)
    } }
    1
}
"""


def make(game):
    (package, space), name = phone.called(game), game.name
    to = root / "out/web" / name
    if to.exists(): shutil.rmtree(to)
    phone.copy(root / "games", to / "games")
    phone.mark(to / "games")
    phone.copy(game, to / "game")
    found = {}
    phone.kits(to / "game/package.blood", game, to, found)
    members = ", ".join(f'"{m}"' for m in ["games", *found, "game", "door"])
    phone.write(to / "workspace.blood", f"Workspace {{ members: [{members}] }}\n")
    # A browser gives the program these functions itself, so they stay open.
    phone.write(to / "door/package.blood", 'Package {\n    name: "door"\n    version: "0.1.0"\n    ffi: Ffi { symbols: ["game_main"], common: Link { ld_flags: ["--allow-undefined"] } }\n    deps: [\n'
                '        Dep { name: "games", source: .Path { path: "../games" }, allow_ffi: true }\n'
                f'        Dep {{ name: "{package}", source: .Path {{ path: "../game" }}, allow_ffi: true, caps: [.Fs, .Stdio, .Env] }}\n    ]\n}}\n')
    phone.write(to / "door/door.blood", DOOR % (phone.PROVIDE, space))
    # What is given out: the page, its script and the files of the game.
    page = to / "page"
    page.mkdir()
    about = json.loads((game / "app.json").read_text("utf-8")) if (game / "app.json").is_file() else {}
    title = about.get("name", name.capitalize())
    phone.write(page / "index.html", (root / "web/page.html").read_text("utf-8").replace("TITLE", html.escape(title)))
    shutil.copy(root / "web/page.js", page / "page.js")
    files = []
    if (game / "assets").is_dir():
        for f in sorted((game / "assets").rglob("*")):
            if f.is_file():
                inside = f.relative_to(game / "assets").as_posix()
                (page / "assets" / inside).parent.mkdir(parents=True, exist_ok=True)
                shutil.copy(f, page / "assets" / inside)
                files.append(inside)
    if "font.ttf" not in files:
        # A page cannot read the computer's fonts. Fira Sans may be given on with its licence.
        (page / "assets").mkdir(exist_ok=True)
        shutil.copy(root / "web/font.ttf", page / "assets/font.ttf")
        shutil.copy(root / "web/font-LICENSE.txt", page / "assets/font-LICENSE.txt")
        files.append("font.ttf")
    phone.write(page / "files.json", json.dumps(files))
    return to


if __name__ == "__main__":
    if len(sys.argv) != 2: sys.exit(__doc__)
    print(make(pathlib.Path(sys.argv[1]).resolve()))
