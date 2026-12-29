# scene_time

Animations over time for the things of a scene, as the editor makes them: files that end in `.time`.

    let opening = g.timeline("gate.time")
    let play = games.Playhead {}
    while g.next() {
        play.step(opening, g.step)
        level.animate(opening, play.at)
        g.show_scene(mut level)
    }

A track is called after its thing and what of it moves: `Gate.at.y`. Spaces in names of things are written as `~`. Tracks with other names are for the game: `play.value(opening, "loud")`.


What of a thing can move.

```blood
pub const TIME_FIELDS: [str; 16]
```

```blood
pub fn Game.timeline(g: Game, name: str) -> Timeline needs { Machine }
```

```blood
pub fn time_track(thing: str, field: str) -> str
```

```blood
pub fn SceneThing.moving(t: SceneThing, field: str) -> f32
```

```blood
pub fn SceneThing.set_moving(mut t: SceneThing, field: str, v: f32)
```

Puts all things where they are at this time.

```blood
pub fn Level.animate(mut l: Level, t: Timeline, at: f32)
```

One key of a track, for tools.

```blood
pub struct TimeSpot { pub at: f32, pub value: f32, pub curve: Curve = .Sine, pub soft: Soft = .Both }
```

```blood
pub fn Timeline.names(t: Timeline) -> Vec<str>
```

```blood
pub fn Timeline.spots(t: Timeline, name: str) -> Vec<TimeSpot>
```

Puts a key there. One that is nearer than a hundredth of a second is replaced.

```blood
pub fn Timeline.put(mut t: Timeline, name: str, s: TimeSpot)
```

```blood
pub fn Timeline.drop_key(mut t: Timeline, name: str, at: f32)
```

```blood
pub fn Timeline.drop_track(mut t: Timeline, name: str)
```

In [`games/scene_time.blood`](../../games/scene_time.blood).
