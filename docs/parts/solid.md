# solid

Solid things in 3D, with a sky, a sun, shadows and lamps. Pictures and words of the same game are drawn over them.

    let crate = g.model(games.Mesh.box(1.0, 1.0, 1.0))
    while g.next() {
        g.space.eye = games.Eye.at(games.v3(-2.5, 4.5, 9.0), games.v3(0.0, 0.0, 0.0))
        g.solid(crate, games.Solid { place: games.v3(0.0, 0.5, 0.0), tint: games.tint(0.5, 0.6, 1.0) })
        g.write("Hello", 40.0, 40.0)
        g.show()
    }

The card is told to draw once for each model, however many things have it, and only what can be seen is handed to it.
Pictures with holes, glass, bumps and the like: `g.model_in(mesh, games.Paint { ... })`. The sky is `g.space.air`, the last touch `g.space.finish`.


One thing in the world. The card reads these 48 bytes as they are.

```blood
pub struct Solid {
    pub place: V3
    /// One that is not all solid, `tint(1.0, 1.0, 1.0, 0.4)`, can be seen through.
    pub tint: u32 = WHITE
    pub spin: Spin = Spin {}
    pub size: V3 = V3 { x: 1.0, y: 1.0, z: 1.0 }
    /// What it is made of, from `made`.
    pub kind: u32 = 0x99
}
```

How rough a surface is, how much of a metal, and how much it glows by itself, each from 0 to 1.

```blood
pub fn made(rough: f32, metal: f32 = 0.0, glow: f32 = 0.0) -> u32
```

A lamp shines to all sides, or as a cone when it has a `way` and is `wide`. Up to 1024 at a time; each costs only where its light falls.

```blood
pub struct Lamp {
    pub place: V3
    pub colour: V3 = V3 { x: 1.0, y: 0.85, z: 0.6 }
    pub power: f32 = 20.0
    /// Metres. Beyond that it is dark.
    pub reach: f32 = 12.0
    /// Where a cone points.
    pub way: V3 = V3 { x: 0.0, y: -1.0, z: 0.0 }
    /// From one edge of the cone to the other, in radians. 0: to all sides.
    pub wide: f32 = 0.0
    /// How much of the cone is taken by its soft edge.
    pub soft: f32 = 0.3
    /// Throws shadows. There is room for 16 cones; a lamp to all sides takes the room of six. The first ones that are seen get it.
    /// A bulb that is drawn around the lamp must not throw any itself: `Paint { throws_shadows: false }`.
    pub shadows: bool = false
    /// How thick it is, in metres, and half of a long one, as a way: a tube of light. It is mirrored that large. `games/lamps_more.blood`.
    pub thick: f32 = 0.0
    pub along: V3 = V3 {}
    /// Which picture of `g.lamp_pictures` it throws, counted from 1. Only for cones.
    pub picture: u32 = 0
}
```

A shape on the card, with the paint that is wrapped around it.

```blood
pub struct Model { n: u32 }
```

How a surface covers what is behind it: all of it, with holes where its picture has none (leaves, fences), or as glass and water do.

```blood
pub enum Cover { Solid, Cut, Through }
```

What a model looks like beyond its shape. `Solid.tint` and `Solid.kind` are multiplied with the pictures.

```blood
pub struct Paint {
    pub sheet: Option<Sheet> = .None
    /// A normal map, with green for up as in glTF, and how strong it is.
    pub bumps: Option<Sheet> = .None
    pub bump: f32 = 1.0
    /// How rough in green, how much of a metal in blue, as in glTF. Give the things `made(1.0, 1.0)` then.
    pub parts: Option<Sheet> = .None
    pub glows: Option<Sheet> = .None
    pub glow: f32 = 1.0
    pub cover: Cover = .Solid
    /// Where a picture less solid than this has a hole.
    pub cut: f32 = 0.5
    /// Also seen from behind.
    pub both_sides: bool = false
    /// Without light it always has its own colour, as a screen or a cartoon does.
    pub lit: bool = true
    pub throws_shadows: bool = true
    /// How often the pictures repeat from 0 to 1 of the mesh.
    pub times: f32 = 1.0
    /// For water with `.Through`: it is clear at the shore and has all of its colour where it is so many metres to the ground. 0: the same everywhere.
    pub deep: f32 = 0.0
    /// Glass with `.Through` that bends what is behind it: how much, 0.5 as real glass, and how thick it is in metres. Its colour is its tint, and frosted glass is rough.
    pub bend: f32 = 0.0
    pub thick: f32 = 0.1
    /// Bumps that hide each other, so many metres deep. The height is the red of `parts`. Not together with `own` or `bend`.
    pub relief: f32 = 0.0
    /// A program of the game's own, and two numbers for it: `games/effect.blood`.
    pub own: Effect = NO_EFFECT
    pub own_a: f32 = 0.0
    /// How it takes the light: `.Usual`, `.Cartoon` in two flat steps, `.Lacquer` with a clear coat over the colour, as cars have, `.Skin`, and `.Brushed` for metal that was brushed across its picture.
    pub kind: PaintKind = .Usual
    pub own_b: f32 = 0.0
}
```

```blood
pub enum PaintKind { Usual, Cartoon, Lacquer, Skin, Brushed }
```

The camera, the light and everything that stands in the world.

```blood
pub struct Space {
    pub eye: Eye = Eye { place: V3 { x: 0.0, y: 3.0, z: 8.0 }, to: V3 {} }
    /// The way to the sun, its colour and its power. `sun_at(hour)` gives the way for a time of day.
    pub sun: V3 = V3 { x: 0.5, y: 1.0, z: 0.4 }
    pub sun_colour: V3 = V3 { x: 1.0, y: 0.95, z: 0.86 }
    pub sun_power: f32 = 3.0
    pub shadows: bool = true
    /// How far from the camera the sun still throws shadows, in metres.
    pub shadow_reach: f32 = 150.0
    /// In how many steps, each wider and coarser, from 1 to 4, and how many dots each has across. Slow cards: 2 and 1024.
    pub shadow_steps: u32 = 4
    pub shadow_dots: u32 = 2048
    /// With how many of the screen's dots 3D is drawn, in each direction: 0.7 is about half of all, enlarged again. From 0.25 to 1. Words and pictures of the page stay sharp.
    pub sharp: f32 = 1.0
    /// What is above. It also lights things from all around, and metals mirror it.
    pub air: Air = Air {}
    /// Without a sky (`air.kind = .Plain`): the light that comes from above and below.
    pub sky: V3 = V3 { x: 0.16, y: 0.20, z: 0.28 }
    pub ground: V3 = V3 { x: 0.07, y: 0.06, z: 0.05 }
    /// How thick the air is for each metre. It has the colour of the sky behind it, or of `Game.back` without one.
    pub fog: f32 = 0.0015
    /// From this height on it gets thinner, to about a third after `fog_high` metres. 0: the same everywhere.
    pub fog_from: f32 = 0.0
    pub fog_high: f32 = 0.0
    /// The first 1024 that can be seen are used.
    pub lamps: Vec<Lamp> = []
    /// What hides other things: `games/solid_hide.blood`.
    pub walls: Vec<Wall> = []
    /// Clouds of fog, up to eight: `games/lamps_more.blood`.
    pub mists: Vec<Mist> = []
    /// Models with many triangles get simpler ones for far away, from now on: `games/mesh_simpler.blood`. Takes a moment while loading.
    pub simpler: bool = false
    /// Glow, brightness, colours and the shade in corners.
    pub finish: Finish = Finish {}
    /// Seconds since the start, for the wind in the clouds.
    pub time: f32 = 0.0
}
```

Makes 3D ready without a model of its own, for games that only draw lines.

```blood
pub fn Game.solid_open(mut g: Game) needs { Card, std.Unsafe }
```

Brings a shape to the card. Without a sheet it is plain, and `Solid.tint` gives its colour.

```blood
pub fn Game.model(mut g: Game, mesh: Mesh, sheet: Option<Sheet> = .None) -> Model needs { Card, std.Unsafe }
```

The same with everything else a surface can have.

```blood
pub fn Game.model_in(mut g: Game, mesh: Mesh, paint: Paint) -> Model needs { Card, std.Unsafe }
```

Shows a thing in the picture that is being made.

```blood
pub fn Game.solid(mut g: Game, model: Model, thing: Solid)
```

In [`games/solid.blood`](../../games/solid.blood).
