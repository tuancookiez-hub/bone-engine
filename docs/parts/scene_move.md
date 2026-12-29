# scene_move

Animations of the models in a scene. Which one plays stands in the file; a game changes it in one line and it goes over softly:

    let _ = level.play_motion(fox, "Run", 0.3)
    let _ = level.play_motion(fox, "Jump", 0.1, again: false)      // also `speed`, `at`, `in_step`
    for name in level.motions(fox) { ... }

`level.play` lets them go on. A game that has no bodies and does not call it says `level.live(g.step)`.


Goes over to an animation of its file within `fade` seconds. The one that plays already goes on. False when there is none of that name.

```blood
pub fn Level.play_motion(mut l: Level, i: u64, name: str, fade: f32 = 0.3, how: Moving = Moving
```

Goes back to how the model stands in its file.

```blood
pub fn Level.rest_motion(mut l: Level, i: u64, fade: f32 = 0.3)
```

The names of all animations of a thing.

```blood
pub fn Level.motions(l: Level, i: u64) -> Vec<str>
```

How long one is, in seconds.

```blood
pub fn Level.motion_long(l: Level, i: u64, name: str) -> f32
```

What it plays: for asking whether it is over, or how far it is.

```blood
pub fn Level.mover(l: Level, i: u64) -> Mover
```

Animations and particles go on. `play` does it too.

```blood
pub fn Level.live(mut l: Level, step: f32)
```

In [`games/scene_move.blood`](../../games/scene_move.blood).
