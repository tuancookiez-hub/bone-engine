# sea

Rain, snow, dust, sparks, plankton: up to a million small pictures in 3D, whose ways the card works out by itself. They cost the processor nothing, but they know of nobody: they fall through roofs.

    while g.next() {
        g.sea(games.Sea { count: 200000, place: g.space.eye.place, size: games.v3(20.0, 10.0, 20.0), way: games.v3(0.0, -9.0, 0.0), life: 1.2, thick: 0.01, stretch: 0.03, tint: games.tint(0.7, 0.8, 0.9, 0.4) })
        ...
    }

Each lives `life` seconds and begins anew somewhere else in the box. They are not sorted, so thin and shining ones look best. What has to bounce, or to come out of a moving thing: `games/particles3.blood`.


```blood
pub struct Sea {
    pub count: u32 = 10000
    /// The middle of the box in which they begin, and half of its size.
    pub place: V3 = V3 {}
    pub size: V3 = V3 { x: 10.0, y: 5.0, z: 10.0 }
    /// Metres a second, and how much they differ from it, to all sides.
    pub way: V3 = V3 { x: 0.0, y: -1.0, z: 0.0 }
    pub spread: f32 = 0.3
    pub pull: f32 = 0.0
    pub life: f32 = 3.0
    /// Metres across, at the start and at the end. 0 at the end: as at the start.
    pub thick: f32 = 0.03
    pub thick_last: f32 = 0.0
    /// Drawn out by what they fly in so many seconds, up to 0.1.
    pub stretch: f32 = 0.0
    pub tint: u32 = WHITE
    pub tint_last: Option<u32> = .None
    pub bright: f32 = 1.0
    /// Soft puffs in place of dots.
    pub puff: bool = false
}
```

```blood
pub fn Game.sea(mut g: Game, s: Sea)
```

In [`games/sea.blood`](../../games/sea.blood).
