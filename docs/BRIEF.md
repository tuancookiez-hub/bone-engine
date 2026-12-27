# Bone Engine: brief for every helper

**Goal.** A game engine in Blood that can stand beside Bevy and Godot, in 2D and 3D. The product is the ENGINE in `games/` and the editor in `editor/`; examples only show it.
Windows runs now, phones are being added, so keep everything that asks the system for something apart from what only calculates.

**What the owner said:** "Do the parity, make it able to compete with the others, dont do tests. I dont need anymore numbers." So build features. No races, no timing, no test matrices.
One small test for something that is easy to get wrong (a parser, a formula) is fine, and so is one look at a picture for each feature.

**Rules**
- Only Blood: no C, no other language, no library beyond the system's own. GLSL only for shaders in `games/shaders`. Do not copy code from Bevy, Godot or others.
- Game code stays short. The loop is `while g.next() { ... g.show() }`; systems are plain functions; the world is a struct with `games.Parts<T>` (`games/entities.blood`). Closures cannot be
  stored and trait methods cannot declare `needs`, so no registry of callbacks.
- No memory taken in every picture once warm.
- Style as in `games/solid.blood` and `games/mesh.blood`: plain words in names and comments, `///` with a short sample on top of each file, no file over 600 lines.
- All of `games` shares one namespace, also private names and those in tests: begin private helpers with your part's word.
- 3D: metres, x right, y up, z towards you, angles in radians, `V3`, `Spin`, `Eye` from `space.blood`. Shapes are `Mesh`, things are `Solid`, lamps and sun are in `g.space`.

**Who owns what.** Work in new files with your part's word wherever you can. In a file of somebody else, add only the few lines that call your code, and name them on your board.

| Part | Word | Owns |
|---|---|---|
| editor2 | `scene_`, `edit_` | `scene*`, `editor/` |
| rest | `path_`, `net_`, and the words of the files | `gltf*`, `skin*` (not `skin_card`), `mesh`, `hull*`, `body*`, new `path*` and `net*`, `examples/models`, `examples/physics`, `examples/rules`, new examples |
| phone | `phone_`, `os_`, `metal_` | `os`, `windows`, `android*`, `iphone*`, `metal*`, `vulkan*`, `sprite_show`, `phone*`, `shaders/*metal*`, `phone/`, `b.ps1` |

Everything else belongs to the lead: add only the lines that call your code, and name them on your board. The parts of the wave before are described in `F:/bone-games-swarm/board/wave3/`.

`games/shaders.blood` is written by `shaders/build.py`: never settle it by hand. The engine is built with Blood 0.0.25 (`E:/blood-tools/blood-0.0.25/x/bin`). New shaders go into the list in `build.py`, one line each. New symbols of Windows go into `games/package.blood` on a line of your own.

**Traps already paid for:** no `as`; number suffixes `1u32`; `mut` again at the call; `let` can change, parameters cannot (`let f = before`); `move` stands before the parameter's name; generic parts need
`T: std.Copy` and `.clone()` to push; settings by name at a call need a struct of defaults as the last parameter or a public function; a `$` in a string is `$$`; two fields of one struct can be lent side by side but
not inside a closure; `provide { games.Card }` needs an outer `provide { std.Unsafe }`; `card_buffer`, `card_room` and `solid_image` use the desk from the front, so call them before writing any order;
Blood refuses to compile inside `C:/Users/tuanc`. `skill_view(name="blood-development")` has more, also `references/games-in-blood.md`.

**Tools**
- From the root of your worktree: `powershell -NoProfile -ExecutionPolicy Bypass -File b.ps1 check --all-errors` | `test` | `build example_models.main --release -o out/models.exe`.
- `b.ps1 guide TOPIC`, `b.ps1 map --sig 'std.f32.*'`.
- Look at your work: `out/models.exe shot F:/.../out/a.bmp 1`, `ffmpeg` to PNG, `vision_analyze`. Never open a window that takes the keyboard from the user, only `shot`. No sound out loud.
- After changes to drawing, once: `VK_INSTANCE_LAYERS=VK_LAYER_KHRONOS_validation` before a `shot` must print no "Validation Error".
- Downloads are untrusted: each in its own new empty folder under `out/`, never run anything from it, `python -I` to read it. Note the licence of every file that is kept in the repo.
- The PC is shared with the user: one build at a time, no command over 4 minutes, no search over whole drives. Stop only programs you started yourself, by their process number.

**Done means:** it builds, the existing tests pass, the example shows the features and was looked at, committed on your branch in small steps (never push or merge). Your board,
`F:/bone-games-swarm/board/<part>.md`, says in plain words what you made, how a game uses it (a short sample), what is missing or not tried, and which lines you added to others' files.
