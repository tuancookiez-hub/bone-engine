# lights2

Lamps and shadows in 2D. Draw the world as always, then the light over it, then the page with words and buttons:

    let night = games.Lights2 {}
    while g.next() {
        g.look(cam)
        ... draw the world ...
        night.lamp(games.Lamp2 { x: hero.x, y: hero.y, reach: 400.0 })
        night.wall_box(crate.x, crate.y, 40.0, 40.0)                  // its middle and size: it throws a shadow
        g.draw_lights(mut night)                                       // everything so far is lit, and the lists are empty again
        g.look_page()
        g.show()
    }

`dark` is the light where no lamp reaches; (1, 1, 1) is as bright as the pictures are. Lamps can make things up to twice as bright. The light is worked out on all cores in a coarse picture that is
enlarged softly, so it costs the same on every card. Pictures have no bumps yet.


```blood
pub struct Lamp2 {
    pub x: f32
    pub y: f32
    pub reach: f32 = 300.0
    pub colour: V3 = V3 { x: 1.0, y: 0.85, z: 0.6 }
    pub power: f32 = 1.0
    pub shadows: bool = true
    /// How soft the edges of shadows are, 0 for hard ones.
    pub soft: f32 = 1.0
    /// A cone: where it points, and how wide it is, in radians. 0: to all sides.
    pub way: f32 = 0.0
    pub wide: f32 = 0.0
}
```

```blood
pub struct Lights2 {
    pub dark: V3 = V3 { x: 0.12, y: 0.13, z: 0.22 }
    /// How many dots across the light has.
    pub fine: u32 = 360
}
```

```blood
pub fn Lights2.lamp(mut l: Lights2, lamp: Lamp2)
```

Something that light does not pass, from one place to another.

```blood
pub fn Lights2.wall(mut l: Lights2, ax: f32, ay: f32, bx: f32, by: f32)
```

```blood
pub fn Lights2.wall_box(mut l: Lights2, x: f32, y: f32, w: f32, h: f32, turn: f32 = 0.0)
```

The edges of all tiles of which `solid` says that they stop light. Edges between two such tiles are left out, and straight ones are put together.

```blood
pub fn Lights2.wall_tiles(mut l: Lights2, t: Tiles, seen: Sight, solid: u32 -> bool)
```

Lights everything that was drawn so far. Call it with the same `look` as the world.

```blood
pub fn Game.draw_lights(mut g: Game, mut l: Lights2) needs { Machine }
```

In [`games/lights2.blood`](../../games/lights2.blood).
