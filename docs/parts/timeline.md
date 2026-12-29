# timeline

Moves any values over time, with events in between: a door, a cut scene, a title that flies in. It is also a small text file, so it can be changed without a new build.

    let door = games.Timeline.new()
    door.key("height", 0.0, 0.0)
    door.key("height", 0.8, 2.4, .Back)              // at 0.8 seconds it is 2.4, and gets there by this curve
    door.event(0.0, "creak")
    let play = games.Playhead {}
    while g.next() {
        play.step(door, g.step)
        gate.place.y = play.value(door, "height")
        for e in play.heard(door) { if e == "creak" { let _ = g.play(creak) } }
    }

One timeline can have any number of play heads: a hundred doors, each at its own time. `Timeline.read(text)` takes lines such as `height 0.8 2.4 Back End` and `at 0.0 creak`.


```blood
pub struct Timeline {
    /// From the end it begins again.
    pub again: bool = false
}
```

```blood
pub fn Timeline.new(again: bool = false) -> Timeline
```

At this second the value is this. The curve is the one that leads there. Keys may come in any order.

```blood
pub fn Timeline.key(mut t: Timeline, name: str, at: f32, value: f32, curve: Curve = .Sine, soft: Soft = .Both)
```

```blood
pub fn Timeline.event(mut t: Timeline, at: f32, name: str)
```

Until the last key or event, in seconds.

```blood
pub fn Timeline.long(t: Timeline) -> f32
```

A value at a time. 0 when there is none of that name.

```blood
pub fn Timeline.value(t: Timeline, name: str, at: f32) -> f32
```

Where somebody is in a timeline.

```blood
pub struct Playhead { pub at: f32 = 0.0, pub pace: f32 = 1.0, pub still: bool = false, pub done: bool = false}
```

```blood
pub fn Playhead.new() -> Playhead
```

```blood
pub fn Playhead.step(mut p: Playhead, t: Timeline, step: f32)
```

```blood
pub fn Playhead.restart(mut p: Playhead)
```

```blood
pub fn Playhead.value(p: Playhead, t: Timeline, name: str) -> f32
```

The events that were passed in the last step.

```blood
pub fn Playhead.heard(p: Playhead, t: Timeline) -> Vec<str>
```

Lines of `name seconds value [curve] [Start, End or Both]`, `at seconds event`, and `again`. What it does not understand is left out. Names have no spaces.

```blood
pub fn Timeline.read(text: str) -> Timeline
```

```blood
pub fn Timeline.text(t: Timeline) -> str
```

In [`games/timeline.blood`](../../games/timeline.blood).
