# ground_made

Ground to raise, lower and paint, while the game runs or in a tool of your own.

    let land = games.Ground.new(129, 129, 1.0)                       // so many corners, a metre apart, its middle at 0, 0
    if land.ray(ray.from, ray.way, 200.0) is .Some(p) {
        if g.held(65u32) { land.raise(p, 6.0, 4.0f32 * g.step) }     // four metres a second, within six metres
        if g.held(66u32) { land.smooth(p, 6.0, g.step * 4.0f32) }
        if g.held(67u32) { land.paint(p, 5.0, sand, g.step * 3.0f32) }
    }
    g.show_ground(mut land)
    let y = land.high_at(x, z)                                       // to stand on
    let shape = hulls.ground(land.mesh())                            // for the physics, when the shaping is done
    let bytes = land.bytes()                                         // for a file; `Ground.read(bytes)`

It is made in pieces of 32 by 32, and only changed ones are made anew. Paint is colour; a sheet given as `land.sheet` lies under it everywhere.


```blood
pub struct Ground {
    pub sheet: Option<Sheet> = .None
    /// How often the sheet repeats in a metre.
    pub times: f32 = 0.25
    pub kind: u32 = 0
}
```

```blood
pub fn Ground.new(wide: u64, deep: u64, step: f32) -> Ground
```

```blood
pub fn Ground.high_at(g: Ground, x: f32, z: f32) -> f32
```

Where a ray meets it.

```blood
pub fn Ground.ray(g: Ground, from: V3, way: V3, reach: f32) -> Option<V3>
```

```blood
pub fn Ground.set_high(mut g: Ground, x: u64, z: u64, high: f32)
```

Less than 0 lowers it.

```blood
pub fn Ground.raise(mut g: Ground, p: V3, radius: f32, much: f32)
```

`much` from 0 to 1.

```blood
pub fn Ground.smooth(mut g: Ground, p: V3, radius: f32, much: f32)
```

Makes it as high as the place itself.

```blood
pub fn Ground.level(mut g: Ground, p: V3, radius: f32, much: f32)
```

```blood
pub fn Ground.paint(mut g: Ground, p: V3, radius: f32, colour: u32, much: f32)
```

```blood
pub fn Ground.mesh(g: Ground) -> Mesh
```

```blood
pub fn Game.show_ground(mut g: Game, mut l: Ground) needs { Card, std.Unsafe }
```

```blood
pub fn Ground.bytes(g: Ground) -> Vec<u8>
```

```blood
pub fn Ground.read(b: [u8]) -> Option<Ground>
```

In [`games/ground_made.blood`](../../games/ground_made.blood).
