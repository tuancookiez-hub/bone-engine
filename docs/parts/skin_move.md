# skin_move

What a figure does: animations one after the other, two of them mixed, one for the arms and another for the legs, and small ones on top.

    m.play(walk, 0.3)                                       // goes over to it within 0.3 seconds
    m.play_mix(walk, run, share)                            // something between the two, in step: `share` from 0 to 1, by his speed

    let arms = g.body_part(man, "Chest", 1u32)              // the chest, the arms and the head. 1: the first bone goes along by half
    m.play_on(arms, wave, 0.2)                              // the legs go on as before
    m.leave(arms, 0.3)
    m.add(breathe, 0.6)                                     // on top of whatever else he does

    for t in steps { if m.passed(walk, t) { g.play(step) } }     // `let steps = g.foot_falls(man, walk, foot)`: when a foot comes down

    m.melt(smile, 0.8)                                      // `let smile = g.melt(man, "Smile")`
    m.look(head, place)                                     // see `games/skin_reach.blood`
    m.step(g.step)


How to play one.

```blood
pub struct Moving {
    /// Begins again at the end. Otherwise it stops in its last pose.
    pub again: bool = true
    pub speed: f32 = 1.0
    /// Where to begin, in seconds.
    pub at: f32 = 0.0
    /// Begins where the one before is, as a share of its length: from walk to run without stumbling.
    pub in_step: bool = false
}
```

A part of the body: `g.body_part(man, "Chest")`.

```blood
pub struct BodyPart { pub n: u32 }
```

```blood
pub const WHOLE_BODY: BodyPart
```

Another shape that a figure can melt into, as a smile: `g.melt(man, "Smile")`.

```blood
pub struct Melt { pub n: u32 }
```

Which animations one figure plays, and how far they are. Every figure has its own.

```blood
pub struct Mover {
    pub pace: f32 = 1.0
}
```

```blood
pub fn Mover.new() -> Mover
```

Goes over to an animation within `fade` seconds. The one that plays already goes on, with the new speed. One that plays only once begins anew when it is over. `m.play(walk, 0.3)`, `m.play(run, 0.3, in_step: true)`, `m.play(jump, 0.1, again: false)`.

```blood
pub fn Mover.play(mut m: Mover, motion: Motion, fade: f32 = 0.2, how: Moving = Moving
```

Mixes two animations for as long as this is said: `share` 0 is all of the first, 1 all of the second. Both begin and end their round together, so the feet of walk and run fall into one.

```blood
pub fn Mover.play_mix(mut m: Mover, slow: Motion, fast: Motion, share: f32, fade: f32 = 0.2, how: Moving = Moving
```

Plays an animation on a part of the body only, over whatever the whole does. Up to three parts can have one at a time.

```blood
pub fn Mover.play_on(mut m: Mover, part: BodyPart, motion: Motion, fade: f32 = 0.2, how: Moving = Moving
```

Lays an animation over all others: what it changes from its first moment on is added, `much` of it. For breathing, flinching, leaning. 0 takes it away again.

```blood
pub fn Mover.add(mut m: Mover, motion: Motion, much: f32 = 1.0, part: BodyPart = WHOLE_BODY, how: Moving = Moving
```

The part of the body goes back to what the whole does.

```blood
pub fn Mover.leave(mut m: Mover, part: BodyPart, fade: f32 = 0.2)
```

Whether the animation on this part has come to its end, or there is none.

```blood
pub fn Mover.over_on(m: Mover, part: BodyPart) -> bool
```

How much of another shape is shown in this picture, from 0 to 1. Like `look`, it is said anew for each picture, after `step`.

```blood
pub fn Mover.melt(mut m: Mover, shape: Melt, much: f32)
```

Time goes on. Once for each picture. What was looked at, reached for and melted into is forgotten, say it after this.

```blood
pub fn Mover.step(mut m: Mover, seconds: f32)
```

What it plays, or goes over to.

```blood
pub fn Mover.now(m: Mover) -> Motion
```

How far that is, in seconds.

```blood
pub fn Mover.at(m: Mover) -> f32
```

Whether an animation came past this moment (in its own seconds) in the last `step`: the foot touches the ground, the sword hits. It counts when at least half of it is seen.

```blood
pub fn Mover.passed(m: Mover, motion: Motion, at: f32) -> bool
```

Whether one that plays only once has come to its end.

```blood
pub fn Mover.over(m: Mover) -> bool
```

In [`games/skin_move.blood`](../../games/skin_move.blood).
