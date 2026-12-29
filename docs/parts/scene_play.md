# scene_play

The bodies of a level: what is `moving` falls, `still` stops it, `hollow` only tells who is inside.

    level.play(g.step)                          // once for each picture; the rules go 60 times a second whatever the screen does
    level.push(ball, games.v3(0.0, 5.0, 0.0))   // its speed, added
    if level.touching("Walker", "Goal") { ... }
    for t in level.touches() { if t.fresh && level.things[t.a].name == "Hero" { ... } }

A thing may be put somewhere else at any time by changing its `at`.


Two things of a level that touch.

```blood
pub struct SceneTouch { pub a: u64, pub b: u64, pub fresh: bool }
```

The rules go on by the time since the last picture.

```blood
pub fn Level.play(mut l: Level, step: f32)
```

Adds to the speed of a body: metres a second, or dots in 2D.

```blood
pub fn Level.push(mut l: Level, i: u64, by: V3)
```

Whether a body stood on something after the last step.

```blood
pub fn Level.stands(l: Level, i: u64) -> bool
```

Whether two things touch, by their names. With `fresh` only in the step in which it began. A goal is a thing whose body only tells who touches it.

```blood
pub fn Level.touching(l: Level, a: str, b: str, fresh: bool = false) -> bool
```

Who touched whom in the last step.

```blood
pub fn Level.touches(l: Level) -> Vec<SceneTouch>
```

In [`games/scene_play.blood`](../../games/scene_play.blood).
