# Lessons

Six short steps to a small game: stars fall, you catch the yellow ones, and a red one ends the game. The whole of it is in [`examples/lesson/main.blood`](../examples/lesson/main.blood), and every piece below is taken from there.

You need Blood 0.0.26. Copy the folder `examples/lesson`, or let the editor make a new project.

## 1. A window

```blood
let g = games.Game.start("Stars")
g.back = (0.02, 0.025, 0.05)
let x: f32 = 640.0
```

`start` opens a window with a page of 1280 by 720 units. It always has that size for your game, however large the window is. `g.back` is the colour behind everything.

Then comes the loop. It runs once for each picture:

```blood
while g.next() {
    // move things, then draw them
    g.show()
}
```

`g.next()` is false when the player closes the window.

## 2. Something that moves

```blood
x = std.f32.clamp(x + g.steer().0 * 600.0f32 * g.step, 60.0, 1220.0)
```

`g.steer()` is the arrows, WASD, or the stick of a game pad, from -1 to 1. `g.step` is the time since the last picture, so speeds are in units a second, and the game goes equally fast on every computer.

```blood
g.box(x, 650.0, 120.0, 24.0, games.tint(0.8, 0.85, 0.95), round: 12.0)
```

Draw everything again in each picture. What is drawn later lies on top.

## 3. Many things

One star is a small `struct`, and all of them are a list:

```blood
@derive(Copy)
struct Star { x: f32, y: f32, speed: f32, bad: bool }
```

A new one comes every half second, with chance from `games.Dice`:

```blood
wait -= g.step
if wait <= 0.0f32 {
    wait = 0.5
    stars.push(Star { x: dice.between(60.0, 1220.0), y: -30.0, speed: dice.between(150.0, 350.0), bad: dice.chance(0.3) })
}
```

```blood
for s in stars { g.circle(s.x, s.y, 18.0, if s.bad { games.tint(0.85, 0.2, 0.2) } else { games.tint(1.0, 0.85, 0.35) }) }
```

## 4. Rules

They fall, and they are caught when they are near enough:

```blood
for i in 0..stars.len() {
    stars[i].y += stars[i].speed * g.step
    let s = stars[i]
    if (s.x - x).abs() < 80.0f32 && (s.y - 650.0f32).abs() < 30.0f32 {
        stars[i].y = 2000.0
        if s.bad { over = true } else { score += 1; let _ = g.play(ding) }
    }
}
```

Those that are below the page go out of the list:

```blood
stars.retain { s => s.y < 800.0f32 }

for s in stars { g.circle(s.x, s.y, 18.0, if s.bad { games.tint(0.85, 0.2, 0.2) } else { games.tint(1.0, 0.85, 0.35) })
```

## 5. Sound

`g.add_sound(games.Sound.make(...))` works a sound out in code, `g.sound("ding.wav")` reads a file from the folder `assets`, and `g.play(ding)` plays it. Pictures are the same: `g.image("star.png")`, then `g.draw(star.at(x, y))`.

## 6. A menu

```blood
if over {
    menu.begin(mut g)
    menu.title("Game over")
    menu.words("Stars: $score")
    if menu.button("Again") { over = false; score = 0; stars.clear() }
    if menu.button("Quit") { break }
    menu.end(mut g)
    g.show()
    continue
}
```

Menus place themselves in the middle and work with mouse, fingers, keys and game pads. The editor makes them too, see `menu_file`.

## Try it

    blood build example_lesson.main --release -o stars.exe
    ./stars.exe
    ./stars.exe shot picture.bmp 4        # a picture of itself after four seconds
    ./stars.exe film film.avi 10          # a film of ten seconds, without sound

## Where to go from here

| You want | Begin with |
|---|---|
| 3D: shapes, models, sun and shadows | [`examples/solid`](../examples/solid/main.blood), [`examples/models`](../examples/models/main.blood) |
| Things that fall and roll | [`examples/physics`](../examples/physics/main.blood) |
| Levels without code | the editor, then [`scene_level`](parts/scene_level.md) |
| Night, lamps and shadows in 2D | [`examples/night`](../examples/night/main.blood) |
| Split screen, mirrors | [`examples/cameras`](../examples/cameras/main.blood) |
| Playing together | [`examples/together`](../examples/together/main.blood) |
| Saving | [`save`](parts/save.md) |
| A phone | [`phone/README.md`](../phone/README.md) |

Every part of the engine has a page: [docs/parts](parts/README.md).
