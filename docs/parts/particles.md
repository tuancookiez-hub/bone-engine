# particles

Sparks, smoke, rain: very many small pictures that live for a moment.

    let sparks = games.Particles.new(20000)
    let fire = sparks.look(games.Look { from, to, first: games.Shade { r: 1.0, g: 0.8, b: 0.3 }, last: games.Shade { r: 0.9, g: 0.1, b: 0.0, solid: 0.0 }, glow: 1.0 })
    let torch = games.Emitter { look: fire, x: 300.0, y: 200.0, rate: 250.0 }

    sparks.spare(g.step)                         // fewer when pictures take too long
    sparks.pour(mut torch, g.step)               // a steady stream
    let _ = sparks.burst(fire, x, y, 40)         // all at once
    sparks.live(g.step)
    sparks.draw(mut g.pictures, -camera_x, -camera_y)

A look says how they fly and how size and colour change over their life. There are never more than `most`, and fewer while the game has no time for them.


```blood
pub struct Shade { pub r: f32 = 1.0, pub g: f32 = 1.0, pub b: f32 = 1.0, pub solid: f32 = 1.0 }
```

```blood
pub struct Look {
    /// The part of the sheet, as in `Picture`.
    pub from: u32
    pub to: u32
    /// The colours at the start, in the middle and at the end. Without a middle one it goes straight from the first to the last.
    pub first: Shade = PARTICLE_WHITE
    pub middle: Option<Shade> = .None
    pub last: Shade = PARTICLE_WHITE
    /// 1: adds light to what is behind it, 0: covers it.
    pub glow: f32 = 0.0
    pub size: f32 = 12.0
    pub size_last: f32 = 0.0
    /// Each one is larger or smaller by up to this part.
    pub vary: f32 = 0.3
    /// Seconds, somewhere between the two.
    pub life: f32 = 0.5
    pub life_most: f32 = 1.0
    /// Dots a second, somewhere between the two.
    pub speed: f32 = 60.0
    pub speed_most: f32 = 200.0
    /// The direction, to the right at 0 and down at a quarter turn, and how far to both sides of it they fly. Half a turn: all around.
    pub turn: f32 = 0.0
    pub spread: f32 = std.f32.PI
    /// How quickly they turn, at most, either way round.
    pub spin: f32 = 0.0
    /// What pulls at them, in dots a second for each second, and how much of their speed the air takes in a second, about.
    pub pull_x: f32 = 0.0
    pub pull_y: f32 = 0.0
    pub drag: f32 = 0.0
}
```

A place where they come out all the time.

```blood
pub struct Emitter {
    pub look: u32
    pub x: f32 = 0.0
    pub y: f32 = 0.0
    /// How many in a second.
    pub rate: f32 = 100.0
    /// They come out anywhere in a box of this size: rain from a wide one.
    pub wide: f32 = 0.0
    pub high: f32 = 0.0
    /// Added to the look's direction, for a rocket that turns.
    pub turn: f32 = 0.0
    pub on: bool = true
    /// The part of the next one that is due.
    pub owed: f32 = 0.0
}
```

```blood
pub struct Particles {
    /// The most there may ever be.
    pub most: u64
    /// Which part of `most` there is time for now, from 0.05 to 1.
    pub plenty: f32 = 1.0
    /// How many were left out.
    pub skipped: u64 = 0
}
```

```blood
pub fn Particles.new(most: u64) -> Particles
```

```blood
pub fn Particles.len(p: Particles) -> u64
```

```blood
pub fn Particles.limit(p: Particles) -> u64
```

```blood
pub fn Particles.clear(mut p: Particles)
```

Makes a look known. Once at the start for each; the number is for `burst` and `Emitter.look`.

```blood
pub fn Particles.look(mut p: Particles, l: Look) -> u32
```

Many at once from one place. How many there was room for.

```blood
pub fn Particles.burst(mut p: Particles, look: u32, x: f32, y: f32, count: u64, turn: f32 = 0.0) -> u64
```

What comes out of an emitter during `step`, evenly spread over that time.

```blood
pub fn Particles.pour(mut p: Particles, mut e: Emitter, step: f32)
```

All of them a moment later. Those above a limit that was just lowered age three times as quickly, so that they fade instead of vanishing.

```blood
pub fn Particles.live(mut p: Particles, step: f32)
```

Lowers the limit when the last picture took too long, and raises it slowly again. `each_second`: how many pictures the game wants to keep.

```blood
pub fn Particles.spare(mut p: Particles, step: f32, each_second: f32 = 60.0)
```

Adds a picture for each, moved by `(x, y)`. Those outside of a page of `wide` by `high` are left out when that is given.

```blood
pub fn Particles.draw(p: Particles, mut out: Vec<Picture>, x: f32 = 0.0, y: f32 = 0.0, wide: f32 = 0.0, high: f32 = 0.0)
```

In [`games/particles.blood`](../../games/particles.blood).
