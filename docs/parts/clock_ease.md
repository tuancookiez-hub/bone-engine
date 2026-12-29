# clock_ease

The usual curves for movement that starts or ends softly, and values that move by themselves:

    let slide = games.Tween.new(-200.0, 640.0, 0.6, .Back)
    ...
    let x = slide.tick(g.step)

or only the curve: `let k = games.ease(.Bounce, t)` with `t` from 0 to 1. The curve is soft at the end unless told otherwise: `games.ease(.Cube, t, .Start)`.


```blood
pub enum Curve {
    Line
    /// t to the power of 2, 3, 4 and 5.
    Square, Cube, Fourth, Fifth
    Sine, Circle, Power
    /// Goes a little too far and comes back.
    Back
    /// Swings around the end like a rubber band.
    Spring
    /// Falls and jumps up a few times.
    Bounce
}
```

Where the curve is soft (where a `Back` goes too far, where a `Bounce` jumps).

```blood
pub enum Soft { Start, End, Both }
```

0 at 0 and 1 at 1; in between as the curve says.

```blood
pub fn ease(curve: Curve, t: f32, soft: Soft = .End) -> f32
```

What happens at the end: stop there, jump back to the start, or go back and forth.

```blood
pub enum Round { Once, Again, Swing }
```

A number on its way from one value to another. It is plain numbers, so it can also be a part of an entity: `games.Parts<games.Tween>`.

```blood
pub struct Tween {
    pub from: f32
    pub to: f32
    pub secs: f32
    pub curve: Curve = .Cube
    pub soft: Soft = .End
    pub round: Round = .Once
    /// Seconds since the start. Below 0 it still waits, so `gone: -0.3` starts a little later.
    pub gone: f32 = 0.0
}
```

```blood
pub fn Tween.new(from: f32, to: f32, secs: f32, curve: Curve = .Cube, soft: Soft = .End, round: Round = .Once) -> Tween
```

Goes on by `step` and gives the value now.

```blood
pub fn Tween.tick(mut t: Tween, step: f32) -> f32
```

```blood
pub fn Tween.value(t: Tween) -> f32
```

Whether it has arrived. Never for one that goes on.

```blood
pub fn Tween.done(t: Tween) -> bool
```

From where it is now to another value, without a jump.

```blood
pub fn Tween.turn_to(mut t: Tween, to: f32)
```

In [`games/clock_ease.blood`](../../games/clock_ease.blood).
