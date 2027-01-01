<h1 align="center">
<picture>
  <source media="(prefers-reduced-motion: reduce) and (max-width: 640px)" srcset="docs/assets/banner-mobile.png">
  <source media="(prefers-reduced-motion: reduce)" srcset="docs/assets/banner.png">
  <source media="(max-width: 640px)" srcset="docs/assets/banner-mobile.webp">
  <img src="docs/assets/banner.webp" width="100%" alt="Bone Engine. 2D and 3D phone games, Blood to the bone, nothing in between. The name is built from bones, with a skull for the O. Beside it are two drawn phones: in one a skull jumps from bone to bone, in the other it runs along a road toward a red sun.">
</picture>
</h1>

<p align="center">
  <a href="LICENSE"><img src="https://img.shields.io/github/license/tuancookiez-hub/bone-engine?label=license&color=2d6a4f" alt="MIT license"></a>
  <a href="https://blood-lang.org"><img src="https://img.shields.io/badge/written%20in-Blood-7a1e2c" alt="Written in Blood"></a>
  <a href="#build"><img src="https://img.shields.io/badge/platforms-Windows%20%7C%20Linux%20%7C%20macOS-e8dcc8?style=flat&labelColor=4a4036" alt="Windows, Linux, macOS"></a>
  <a href="https://github.com/tuancookiez-hub/bone-engine/commits/master"><img src="https://img.shields.io/github/last-commit/tuancookiez-hub/bone-engine/master?color=6b5b4f" alt="Last commit"></a>
</p>

**Bone Engine is a 2D and 3D engine for making phone games in the [Blood](https://blood-lang.org) language.** You build on Windows today; Mac and Linux may follow.
No C, no Rust, no SDL: it talks straight to the system and to the graphics card. Only the shaders are GLSL, and they are already inside, so a game is Blood from its first line to its last.

> **Early preview.** No real phone has run it yet. An earlier version ran on Mac, Linux, an Android emulator and an iPhone simulator; the present one was only compiled for phones.
> What works today are small 2D and 3D games on Windows. It will still change, and so will Blood.

An independent project, inspired by Bevy and not affiliated with the Blood team. The phones in the banner are drawn; the pictures below are real.

[A whole game](#a-whole-game) · [Onto a phone](#onto-a-phone) · [Entities](#many-things-entities) · [The editor](#the-editor) · [What there is](#what-there-is) · [Speed](#speed) · [Not yet](#not-yet) · [Build](#build) · [Kits](#kits)

<img src="docs/assets/shown.jpg" width="100%" alt="Four pictures in frames of bone, taken by the engine itself: five heroes among 180 skeletons, a pond at night with lamps and a fire, crates and a swinging ball in the physics yard, and light and shadows in 2D.">

These are [`heroes`](examples/heroes/main.blood), [`looks`](examples/looks/main.blood), [`physics`](examples/physics/main.blood) and [`night`](examples/night/main.blood) from the [examples](examples).

## A whole game

Catch the coins, from [`examples/hello`](examples/hello/main.blood). The finished program is 1.6 MB.

```blood
pub fn main() -> u8 {
    provide { std.sys.Host, std.tasks.PoolTasks, std.Unsafe } { provide { games.Os, games.Card, games.Audio } {
        let g = games.Game.start("Hello")
        let hero = g.image("hero.png", false)
        let ding = g.add_sound(games.Sound.make(988.0, 0.25, wave: .Square, volume: 0.2, end: 0.2))
        let (x, y): (f32, f32) = (640.0, 400.0)
        let (coin_x, coin_y): (f32, f32) = (900.0, 300.0)
        let score: u64 = 0
        while g.next() {
            let (dx, dy) = g.steer()
            x += dx * 320.0f32 * g.step
            y += dy * 320.0f32 * g.step
            if (x - coin_x).abs() < 50.0f32 && (y - coin_y).abs() < 60.0f32 {
                score += 1
                let _ = g.play(ding)
                coin_x = 100.0f32 + (score * 367 % 1080).to_f32()
                coin_y = 160.0f32 + (score * 211 % 480).to_f32()
            }
            g.circle(coin_x, coin_y, 18.0, games.tint(1.0, 0.78, 0.25))
            g.draw(games.Sprite { cut: hero, x, y, w: 80.0, h: 100.0 })
            g.write("Coins: $score", 40.0, 30.0)
            g.show()
        }
    } }
    0u8
}
```

- The two `provide` lines hand the game its window, card, sound and cores. They are the same in every game.
- `g.steer()` is the arrows, WASD or the stick of a game pad. `g.step` is the time since the last picture.
- Files are looked for in `assets`. A missing picture is shown in pink, a missing sound is silence, and the reason is written out.
- `mygame shot FILE.bmp 2` lets any game take a picture of itself after two seconds, the same one every time. Good for tests.

## Onto a phone

[phone/README.md](phone/README.md) shows how a game becomes an Android or iPhone app. A game can also be a view inside a [Bone Native](https://github.com/tuancookiez-hub/bone-native) app, the framework for
phone apps in Blood. Fingers, a stick and buttons on the screen, vibration, tilt and the keyboard on the screen are written, but still have to be tried on a real phone.

## Many things: entities

An entity is only a number. What it has lies in lists, one for each kind, and a system is an ordinary function.

```blood
@derive(Copy) struct Speed { x: f32, y: f32 }

struct World { all: games.Entities, places: games.Parts<games.Place>, speeds: games.Parts<Speed> }

fn add_bird(mut w: World, x: f32) {
    let bird = w.all.spawn()
    w.places.put(bird, games.Place { x, y: 100.0 })
    w.speeds.put(bird, Speed { x: 60.0, y: 0.0 })
}

fn fly(mut w: World, step: f32) {
    let n = games.line_up(mut w.places, mut w.speeds)      // from here on the same index is the same entity
    for i in 0..n { w.places.items[i].x += w.speeds.items[i].x * step }
}

fn tidy(mut w: World) {                                    // once for each picture, after `w.all.remove(...)`
    w.places.sweep(w.all)
    w.speeds.sweep(w.all)
}
```

Every kind is known when the game is built, so a wrong one is a mistake at your desk and not in the player's hands. The price: you call your systems yourself, in the order you
want, where Bevy works that out while the game runs.

## The editor

![The editor with an island, trees, torches and a gate](docs/pictures/editor.jpg)

    blood build editor.main --release -o editor.exe
    editor.exe                      # or: editor.exe MY-PROJECT

Put shapes, models, pictures, lamps, particles, sounds, joints and a walker into a scene, move, turn and resize them with the mouse, paint tile maps, choose sky, sun and haze, press Play, and
go on where you were. A thing with all on it can become a piece that stands in many places: whoever changes the piece changes all of them. `File`, `New project` makes
a folder with a small game in 2D or 3D that builds as it is. F1 shows all keys. It is made with the engine itself.

A scene is a text file that is easy to read and to compare:

    box "Crate" in "Floor"
        at 0 0.5 -2
        turn 0 45 0
        colour #b3543a
        body moving
        value "health" 100

A game shows it, finds things by name and changes them:

```blood
let level = g.scene("level1.scene")
while g.next() {
    if level.find("Door") is .Some(door) { level.things[door].turn.y += 90.0f32 * g.step }
    g.play_scene(mut level)                 // walkers, bodies, animations, particles. Without walkers: `level.play(g.step)`
    g.show_scene(mut level)
    g.show()
}
```

One line each, while it plays:

```blood
level.world.hour = 18.0                              // the sun goes down. Also `level.world.look("night")`
let _ = level.play_motion(fox, "Run", 0.3)           // goes over to another animation
level.burst(sparks, 50)                              // `level.things[fire].works = false` puts it out
g.sound_of(mut level, ding)
if level.touching("Hero", "Goal") { ... }
```

A broken file names its line, and what a newer engine wrote is kept.

## In the browser, and while you work

    powershell -File web/build.ps1 examples/hello              # makes out/web/hello/page, for any web server; web/build.sh on Mac and Linux
    powershell -File tools/live.ps1 example_hello.main examples/hello    # builds anew whenever the code is saved, and the game goes on where it was

The browser has 2D, words, menus and sound so far, and has not been tried yet. It needs one that knows JavaScript Promise Integration, such as a new Chrome or Edge.

## What there is

To begin: [six short lessons](docs/GUIDE.md). Every part has a page in [docs/parts](docs/parts/README.md), and each file has a sample on top.

| For | Look at |
|---|---|
| Entities, and who is near whom among thousands | `entities`, `grid` |
| Pictures, sheets, layers, stretched panels, frames | `sprite`, `sprite_sheet`, `sprite_film`, `image` |
| 3D: shapes, things, camera, sun, shadows, lamps, glass, leaves, bumps | `solid`, `mesh`, `space` |
| Sky for every hour, light from it, clouds, stars; glow, brightness and colours | `sky`, `glow` |
| Fire, smoke and rain in 3D | `particles3` |
| From a click to a place in the world and back; lines and boxes to look for faults | `solid_ray`, `solid_line` |
| Camera that follows, zooms, turns and shakes; tile maps; shapes | `camera`, `tiles`, `shapes` |
| Models from glTF files as Blender writes them, animations, pictures that repeat | `gltf_show`, `skin`, `sheet_surface` |
| Text from font files, with wrapping, borders and shadows, from left and right, emoji; fields to type into | `text_game`, `text_write`, `text_field` |
| Effects and music from WAV, Ogg and MP3 or worked out in code, at places in the world, with echo and rooms | `sound_game`, `sound_space`, `sound_make` |
| Keys, mouse, wheel, game pads, fingers, a stick and buttons on the screen | `keys`, `pads`, `fingers`, `thumbs` |
| Equal steps, timers, curves, tweens | `clock`, `clock_ease` |
| Menu, play and pause; news between systems | `state`, `messages` |
| Things that hang on other things | `family` |
| Physics in 2D: things that fall, tip and roll, rays, touches; hinges, ropes, springs | `body`, `body_ask`, `body_joint` |
| Physics in 3D: bodies, ground from a mesh, rays; joints, cars, rag dolls; a character that walks | `hull`, `hull_shape`, `hull_ground`, `hull_ask`, `hull_joint`, `hull_walk` |
| Sparks, smoke and rain, fewer when the PC is too slow | `particles` |
| Buttons, saved progress | `button`, `save` |
| Menus that place themselves, for mouse, fingers, keys and pads | `menu` |
| What the player wants to do, with keys that can be changed | `actions` |
| Full screen, holding the mouse, title, icon, pointer | `window_game` |
| Your own shaders in GLSL | `effect` |
| Free shapes, curves, words and bars in the 3D world, clicking on things | `shape_free`, `curve`, `board`, `pick` |
| A figure that runs and jumps in 2D | `runner` |
| Any value over time, with events; chance and noise | `timeline`, `dice` |
| Loading beside the game, giving a level back, taking changed files, packed pictures | `loading`, `keep`, `packed` |
| Gestures, vibration, tilt, sharing, battery, the keyboard on the screen, reminders | `gestures`, `phone_feel`, `phone_typing`, `phone_remind` |
| How fast it goes; what the physics feels | `speed`, `show_shapes` |
| Finding ways on tile maps and in 3D, crowds that keep apart, doors that shut | `path`, `path_map`, `path_crowd` and the files beside them |
| Walk and run mixed, legs and arms apart, looking and reaching, faces, footsteps | `skin_move`, `skin_reach` |
| A car, water that carries, rag dolls | `hull_car`, `hull_water`, `skin_doll` |
| How a figure decides: moods, and plans as data | `mood`, `plan` |
| Playing together over a network | `net` and the files beside it |
| One game in several languages | `words` |
| Which system this is, and how much a weak one draws | `system`, `phone_looks` |
| Scenes from the editor: loading, showing, changing, bodies | `scene_level`, `scene_play`, `scene` |
| In scenes: sky and light, animations, particles, sounds, joints, walkers | `scene_world`, `scene_move`, `scene_stuff`, `scene_sound`, `scene_joint`, `scene_walk` |
| Panels, fields, sliders, lists, menus, colours for tools | `scene_ui` and the files beside it |
| Trying a program with made-up clicks and keys | `scene_act` |

## Speed

<picture>
  <source media="(max-width: 640px)" srcset="docs/assets/speed-mobile.png">
  <img src="docs/assets/speed.png" width="100%" alt="Bar chart of frames per second with 50,000 enemies, more is better. Bone Engine 160, MonoGame 139, Phaser 25, Bevy 18, LOVE2D 11, Godot 11.">
</picture>

A horde of 50,000 that chases the player, pushes itself apart, is shot at and leaves sparks, with the same rules in six engines. Frames per second on one PC (RTX 3070, 12 threads),
median of 5 rounds in turns, 30 December 2026, while other programs also used the PC.

| Engine | Language | Frames per second | Lowest to highest |
|---|---|---|---|
| **Bone Engine**, with entities | Blood | **160** | 151 to 192 |
| MonoGame 3.8 | C# | 139 | 129 to 156 |
| Phaser 4.3, in Chrome | JavaScript | 25 | 21 to 30 |
| Bevy 0.20.1 | Rust | 18 | 16 to 23 |
| LÖVE 11.5 | Lua | 11 | 10 to 12 |
| Godot 4.8 | GDScript | 11 | 11 to 12 |

- This was measured on a PC. There are no numbers from phones yet.
- MonoGame is close: the slowest rounds of ours and its fastest ones overlap.
- LÖVE and Phaser run the rules on one core, the others on all. Godot in C++ and an expert's own drawing code for Bevy could be faster.
- Run it yourself: `python bench/market.py`. The rules are in `survivors/`, `rivals/` and `rival-bevy/src/bin/horde.rs`.

## Not yet

- **A real phone.** That comes first.
- **Much of what is newest was only compiled, not tried:** the browser, light that bounces, sealed network lines and finding games on the same network, the microphone, films in a game, and the
  code window and animation boxes of the editor.
- Sound was never listened to on any system but by its numbers, and game pads were not tried.
- Playing together: two programs on one computer did, two computers not yet.
- Models: files packed with Draco or meshopt, more than four bones for a corner. Sound: Opus. Text: a dictionary for Thai, the spelling rules of Khmer, Burmese and Tibetan.
- Most of it was tried by tests, made-up clicks and pictures that programs take of themselves. Few hands have played with it.

The open list beside Godot, Bevy and Fyrox: [docs/COMPARE.md](docs/COMPARE.md).

## Build

Blood 0.0.28. Windows and Linux need a Vulkan driver, a Mac has Metal:

    blood build example_hello.main --release -o examples/hello/hello.exe
    cd examples/hello
    ./hello.exe

A program looks for its pictures in the folder `assets` beside it or where it was started, so it belongs into the folder of its example. `blood test` runs the tests.
Without the tools of Microsoft in the PATH, `powershell -File b.ps1 build ...` finds them first. Keep the project outside of your user folder: Blood refused to compile in there.

## Kits

Extras that a game adds only when it wants them, such as buying inside of the game: [kits/README.md](kits/README.md), also for making your own.

## Licence

[MIT](LICENSE). The fox and other files of the examples: [examples/models/assets/LICENSES.md](examples/models/assets/LICENSES.md). The heroes and skeletons are
[KayKit's](examples/heroes/assets/LICENSES.md), by Kay Lousberg (CC0). The pictures of bone are drawn in Blood: [docs/art](docs/art); their fonts Anton and Open Mono are under the
[OFL](docs/art/Anton-OFL.txt).
