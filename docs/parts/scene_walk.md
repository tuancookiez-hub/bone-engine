# scene_walk

Walkers: ready figures with a camera that follows, in 3D and seen from the side in 2D. With one of them in a scene this is a whole game:

    let level = g.scene("level1.scene")
    while g.next() {
        g.play_scene(mut level)                              // keys, mouse and pad for the walkers, then `level.play`
        g.show_scene(mut level)
        g.show()
    }

WASD, arrows or the left stick walk, Shift runs, Space or A jumps, a pressed mouse button or the right stick turns the camera.
Hang a model on a walker and it is seen in place of the capsule; its feet are at 0 and it looks along -z. Animations with names like idle, walk, run and jump
play by themselves. A game that steers for itself says `level.walk(i, way)` and `level.jump(i)` in place of `g.steer_scene(mut level)`.


Where a walker is to go, in metres or dots a second. It goes on until it is told otherwise.

```blood
pub fn Level.walk(mut l: Level, i: u64, way: V3)
```

It jumps when it stands, or did a moment ago, or will in a moment.

```blood
pub fn Level.jump(mut l: Level, i: u64)
```

Keys, mouse and pad for all walkers that `leads`, and `level.play`.

```blood
pub fn Game.play_scene(mut g: Game, mut l: Level)
```

```blood
pub fn Game.steer_scene(mut g: Game, mut l: Level)
```

In [`games/scene_walk.blood`](../../games/scene_walk.blood).
