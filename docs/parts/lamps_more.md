# lamps_more

Lamps with a size, lamps that throw a picture, fog with a shape, bounced light, glass that bends, and skies with real brightness.

    g.space.lamps.push(games.Lamp { place, thick: 0.1, along: games.v3(1.0, 0.0, 0.0) })          // a tube, two metres long
    g.lamp_pictures(g.surface("windows.png"))                        // squares side by side, black where no light comes through
    g.space.lamps.push(games.Lamp { place, way, wide: 0.9, picture: 1, shadows: true })
    g.space.mists = [games.Mist { place, size: games.v3(8.0, 1.5, 8.0), thick: 0.3 }]              // kept until you change it
    let glass = g.model_in(bottle, games.Paint { cover: .Through, bend: 0.5, thick: 0.2 })         // shown with a tint that is hardly solid
    g.space.air = g.sky_hdr("evening.hdr")                           // twice as wide as high; poly haven and others have free ones

Light that walls and floors throw back is worked out once, while loading, for things that stand still. It takes some seconds on all cores, so keep the result in a file:

    let light = g.light_bake([(room, games.Solid { place: games.V3 {}, tint })], games.v3(-10.0, 0.0, -10.0), games.v3(10.0, 6.0, 10.0))
    g.light_use(light)                                               // from now on. `light.bytes()` and `LightGrid.read(bytes)` for a file

The sun stands as in `g.space.sun` at that moment; when it moves, bake again, or keep several. The sky may change: what is kept is how much of it each place sees.


```blood
pub struct Mist { pub place: V3 = V3 {}, pub size: V3 = V3 { x: 5.0, y: 1.0, z: 5.0 }, pub thick: f32 = 0.2, pub colour: V3 = V3 { x: 1.0, y: 1.0, z: 1.0 } }
```

```blood
pub fn Game.lamp_pictures(mut g: Game, sheet: Sheet) needs { Card, std.Unsafe }
```

An image in Radiance's form (`.hdr`). In `range` how bright the brightest dot is.

```blood
pub fn hdr_read(b: [u8]) -> Option<(Image, f32)>
```

The sky as a picture that also lights the world. When it cannot be read, the usual sky stays.

```blood
pub fn Game.sky_hdr(mut g: Game, name: str) -> Air needs { Machine }
```

```blood
pub struct LightGrid {}
```

```blood
pub struct BakeHow {
    /// How many places along x, y and z. All together at most 2048.
    pub across: u32 = 16
    pub up: u32 = 6
    pub deep: u32 = 16
    pub rays: u32 = 256
    /// How often light is thrown back.
    pub bounces: u32 = 3
}
```

```blood
pub fn Game.light_use(mut g: Game, l: LightGrid) needs { Card, std.Unsafe }
```

How strong it is: 1 as it is, 0 not at all.

```blood
pub fn Game.light_power(mut g: Game, much: f32)
```

```blood
pub fn LightGrid.bytes(l: LightGrid) -> Vec<u8>
```

```blood
pub fn LightGrid.read(b: [u8]) -> Option<LightGrid>
```

`things`: shapes and where they stand, with their tint as colour. `low` and `high` are the corners of the part of the world in which light is worked out; outside of it all is as before.

```blood
pub fn Game.light_bake(g: Game, things: [(Mesh, Solid)], low: V3, high: V3, how: BakeHow = BakeHow {}) -> LightGrid needs { std.tasks.Tasks }
```

In [`games/lamps_more.blood`](../../games/lamps_more.blood).
