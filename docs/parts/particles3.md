# particles3

Fire, smoke, rain and dust in 3D: small pictures that face the camera. They are used as `Particles` are, with places in metres.

    let sparks = games.Particles3.new(5000)
    let smoke = sparks.look(games.Look3 { puff: true, light: 1.0, first: games.Shade { solid: 0.4 }, last: games.Shade { solid: 0.0 }, size: 0.4, size_last: 2.0, life: 3.0, life_most: 5.0 })
    let chimney = games.Emitter3 { look: smoke, place: games.v3(0.0, 4.0, 0.0), rate: 12.0 }

    sparks.pour(mut chimney, g.step)                  // a steady stream
    let _ = sparks.burst(fire, place, 40)             // all at once
    sparks.live(g.step)
    g.particles3(sparks)                              // between `next` and `show`

They fade softly where they go into a wall or the ground, and may take the light of the sky, the sun and the lamps.


```blood
pub struct Look3 {
    /// A part of a sheet. Without one it is a soft dot, or a puff of smoke.
    pub cut: Option<Cut> = .None
    pub puff: bool = false
    /// The colours at the start, in the middle and at the end.
    pub first: Shade = PARTICLE_WHITE
    pub middle: Option<Shade> = .None
    pub last: Shade = PARTICLE_WHITE
    /// 1: adds light to what is behind it, 0: covers it.
    pub glow: f32 = 0.0
    /// How bright it shines. From about 2 on it glows.
    pub bright: f32 = 1.0
    /// 0: shines by itself, as fire does. 1: is lit from around, as smoke is.
    pub light: f32 = 0.0
    /// It fades over this many metres before what it goes into. 0: a hard edge.
    pub soft: f32 = 0.3
    /// Metres.
    pub size: f32 = 0.1
    pub size_last: f32 = 0.0
    /// Each one is larger or smaller by up to this part.
    pub vary: f32 = 0.3
    /// Seconds, somewhere between the two.
    pub life: f32 = 0.5
    pub life_most: f32 = 1.0
    /// Metres a second, somewhere between the two.
    pub speed: f32 = 0.5
    pub speed_most: f32 = 1.5
    /// Where they fly, and how far to all sides of it, in radians. Half a turn: all around.
    pub way: V3 = V3 { x: 0.0, y: 1.0, z: 0.0 }
    pub spread: f32 = 0.4
    pub spin: f32 = 0.0
    /// What pulls at them, in metres a second for each second, and how much of their speed the air takes in a second, about.
    pub pull: V3 = V3 {}
    pub drag: f32 = 0.0
    /// How strongly the air stirs them about.
    pub stir: f32 = 0.0
    /// Drawn out along their way by what they fly in so many seconds: rain, sparks.
    pub stretch: f32 = 0.0
    /// They bounce off a flat floor at this height and keep that part of their speed.
    pub floor: Option<f32> = .None
    pub bounce: f32 = 0.4
}
```

A place where they come out all the time.

```blood
pub struct Emitter3 {
    pub look: u32
    pub place: V3 = V3 {}
    /// How many in a second.
    pub rate: f32 = 50.0
    /// They come out anywhere in a box of this size.
    pub size: V3 = V3 {}
    /// Turns the look's direction, for a rocket that turns.
    pub spin: Spin = Spin {}
    pub on: bool = true
    /// The part of the next one that is due.
    pub owed: f32 = 0.0
}
```

```blood
pub struct Particles3 {
    /// The most there may ever be.
    pub most: u64
    /// Which part of `most` there is time for now, from 0.05 to 1.
    pub plenty: f32 = 1.0
}
```

```blood
pub fn Particles3.new(most: u64) -> Particles3
```

```blood
pub fn Particles3.len(p: Particles3) -> u64
```

```blood
pub fn Particles3.limit(p: Particles3) -> u64
```

```blood
pub fn Particles3.clear(mut p: Particles3)
```

Makes a look known. Once at the start for each; the number is for `burst` and `Emitter3.look`.

```blood
pub fn Particles3.look(mut p: Particles3, l: Look3) -> u32
```

Many at once from one place. How many there was room for.

```blood
pub fn Particles3.burst(mut p: Particles3, look: u32, place: V3, count: u64, spin: Spin = Spin
```

What comes out of an emitter during `step`, evenly spread over that time.

```blood
pub fn Particles3.pour(mut p: Particles3, mut e: Emitter3, step: f32)
```

All of them a moment later. Those above a limit that was just lowered fade three times as quickly.

```blood
pub fn Particles3.live(mut p: Particles3, step: f32)
```

Lowers the limit when the last picture took too long, and raises it slowly again. `each_second`: how many pictures the game wants to keep.

```blood
pub fn Particles3.spare(mut p: Particles3, step: f32, each_second: f32 = 60.0)
```

Shows them in the picture that is being made. All that are shown in one picture are drawn from the farthest to the nearest, after glass and water.

```blood
pub fn Game.particles3(mut g: Game, p: Particles3)
```

In [`games/particles3.blood`](../../games/particles3.blood).
