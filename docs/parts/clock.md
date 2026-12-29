# clock

Time for the rules: steps that are always equally long, and timers.

The screen shows 60, 144 or 40 pictures a second; the rules always go 60 times a second, so the game plays the same everywhere:

    let clock = games.Clock.new(60.0)
    while g.next() {
        clock.add(g.step)
        while clock.due() { w.live(clock.size) }
        draw(w, clock.rest())
    }

`rest` tells how far the picture is between the last step and the next, from 0 to 1. For smooth pictures remember where a thing was before its last step and
draw it at `std.f32.lerp(before, now, clock.rest())`, a turned one at `games.lerp_turn(before, now, clock.rest())`.


```blood
pub struct Clock {
    /// Seconds in one step.
    pub size: f32
    /// How many steps one picture may ask for. After a slow picture the rest is let go: the game slows down for a moment, instead of taking ever longer to catch up.
    pub most: u32 = 5
    /// 0.5 for slow motion, 2 for double speed, 0 to stand still.
    pub pace: f32 = 1.0
    /// How many steps there were, and how many seconds were let go.
    pub steps: u64 = 0
    pub lost: f64 = 0.0
}
```

```blood
pub fn Clock.new(each_second: f32) -> Clock
```

Adds the time since the last picture.

```blood
pub fn Clock.add(mut c: Clock, step: f32)
```

Whether another step is to be done now. Takes it off the time that is left.

```blood
pub fn Clock.due(mut c: Clock) -> bool
```

How far the picture is between the last step and the next one, from 0 to 1.

```blood
pub fn Clock.rest(c: Clock) -> f32
```

Between two directions, the short way round.

```blood
pub fn lerp_turn(a: f32, b: f32, t: f32) -> f32
```

Rings after a time, once or again and again:  let reload = games.Timer.every(0.5) for _ in 0u32..reload.tick(step) { w.shoot() }

```blood
pub struct Timer {
    pub secs: f32
    /// Seconds since the start, or since it last rang.
    pub gone: f32 = 0.0
    pub again: bool = false
    pub still: bool = false
}
```

```blood
pub fn Timer.once(secs: f32) -> Timer
```

```blood
pub fn Timer.every(secs: f32) -> Timer
```

Goes on by `step` and tells how often it rang: 0 or 1, and more when a repeating one is shorter than the step.

```blood
pub fn Timer.tick(mut t: Timer, step: f32) -> u32
```

Whether one that rings once has rung.

```blood
pub fn Timer.done(t: Timer) -> bool
```

How much of the time is over, from 0 to 1.

```blood
pub fn Timer.part(t: Timer) -> f32
```

```blood
pub fn Timer.restart(mut t: Timer)
```

In [`games/clock.blood`](../../games/clock.blood).
