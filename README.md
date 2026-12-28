# Bone Engine

**A 2D and 3D game engine in pure [Blood](https://blood-lang.org).** Inspired by Bevy, written from scratch. No C, no Rust, no SDL: it talks straight to Windows and to the graphics
card. Only the shaders are GLSL, and they are already inside, so a game is Blood from its first line to its last.

Early work. It runs on Windows with a Vulkan graphics card. Phones, inside a [Bone Native](https://github.com/tuancookiez-hub/bone-native) screen, compile for Android and the iPhone but have not run on one yet: see [phone/README.md](phone/README.md).

## A whole game

Catch the coins, from [`examples/hello`](examples/hello/main.blood). The finished program is 1.3 MB.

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

## What there is

Each file has a sample on top.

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
| Scenes from the editor: loading, showing, changing, bodies | `scene_level`, `scene_play`, `scene` |
| In scenes: sky and light, animations, particles, sounds, joints, walkers | `scene_world`, `scene_move`, `scene_stuff`, `scene_sound`, `scene_joint`, `scene_walk` |
| Panels, fields, sliders, lists, menus, colours for tools | `scene_ui` and the files beside it |
| Trying a program with made-up clicks and keys | `scene_act` |

## Speed

A horde that chases the player, pushes itself apart, is shot at and leaves sparks, with the same rules in both engines. Pictures a second on one PC (RTX 3070, 12 threads),
28 December 2026, median of 3 rounds in turns, while other programs also used the PC.

| Enemies | Ours, with entities | Bevy 0.20.1 |
|---|---|---|
| 10,000 | **922** | 94 |
| 50,000 | **217** | 23 |

- Bevy draws its normal sprites here. An expert's own drawing code for Bevy could come closer.
- Hand-made lists instead of entities reach 271 with 50,000 enemies.
- Run it yourself: `python bench/horde.py`. The rules are in `survivors/` and `rival-bevy/src/bin/horde.rs`.

## Not yet

- Phones compile, for Android and the iPhone, and nobody has seen a game run on one. The iPhone draws 3D the plain way so far: no sky, glow, bones or see-through things.
- Mac and Linux. Other graphics cards than the one above were not tried.
- 3D: things mirrored in each other, light that bounces, decals, faces that change their shape (morph targets), one animation for the legs and another for the arms.
- Physics runs on one core, and a body is one shape, not several.
- Finding ways around walls, and playing over a network.
- Sound: Opus. Text: a dictionary for Thai, the spelling rules of Khmer, Burmese and Tibetan.
- Most of it was tried by tests, made-up clicks and pictures that programs take of themselves. Few hands have played with it, and few ears have heard it.

## Build

Blood 0.0.25, with a Vulkan driver:

    blood build example_hello.main --release -o hello.exe
    blood test

On the PC this is made on, `b.ps1` sets the compiler's paths first: `powershell -File b.ps1 test`.
