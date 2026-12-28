"""Puts a game into an app made with Bone Native: python phone/view.py GAME_FOLDER APP_FOLDER
Copies the engine and the game into APP/parts, writes APP/game_door.blood, through which the app reaches the game, brings the game's assets over, and
names the parts in APP/package.blood. Run it again after a change of the game. Your own files of the app stay as they are.

The app shows the game with `v.canvas("game", runs, style) { move news => .Game(move news) }` and says <key>BoneCanvas</key><true/> in its Info.plist."""
import pathlib, re, shutil, sys
import app as phone

DOOR = """/// Written by phone/view.py: how the page reaches the game. See bone/canvas.blood and games/phone_view.blood.
namespace app

extern service GameCalls { @c_symbol("game_play") fn play() -> std.ffi.CFn<fn(u64) -> u64>; }

/// The game, on a thread of its own.
@c_fn("game_play")
pub fn game_play(box: u64) -> u64 {
    %s
        %s.play()
        games.phone_ended(box)
    } }
    // What comes back when the game stopped on a fault is 0.
    1
}

@c_fn("bone_canvas_app")
pub fn game_canvas(what: u32, which: u64, a: u64, b: u64, c: u64) -> u64 {
    provide { std.Unsafe } { provide { games.Os, GameCalls } { games.phone_view(what, which, a, b, c, GameCalls.play().raw()) } }
}
"""


def put(game, to):
    name, space = phone.called(game)
    shutil.rmtree(to / "parts", ignore_errors=True)
    phone.copy(phone.root / "games", to / "parts/games")
    phone.mark(to / "parts/games")
    phone.copy(game, to / "parts/game")
    phone.beside(to / "parts/game/package.blood")
    phone.write(to / "game_door.blood", DOOR % (phone.PROVIDE, space))
    if (game / "assets").is_dir():
        shutil.copytree(game / "assets", to / "assets", dirs_exist_ok=True)
    text = (to / "package.blood").read_bytes().decode().replace("\r\n", "\n")
    if "parts/games" not in text:
        deps = re.search(r"deps: \[", text)
        if not deps or re.search(r"^\s*ffi:", text, re.M):
            sys.exit("Please add the parts to package.blood by hand, as in phone/in_app/package.blood")
        text = text[:deps.start()] + 'ffi: Ffi { symbols: ["bone_canvas_app", "game_play"] }\n    ' + text[deps.start():deps.end()] + (
            '\n        Dep { name: "games", source: .Path { path: "parts/games" }, allow_ffi: true }'
            '\n        Dep { name: "' + name + '", source: .Path { path: "parts/game" }, allow_ffi: true, caps: [.Fs, .Stdio, .Env] }\n        ') + text[deps.end():].lstrip()
        phone.write(to / "package.blood", text)


if __name__ == "__main__":
    if len(sys.argv) != 3:
        sys.exit(__doc__)
    put(pathlib.Path(sys.argv[1]).resolve(), pathlib.Path(sys.argv[2]).resolve())
