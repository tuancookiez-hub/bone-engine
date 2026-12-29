# decal

Pictures that lie on whatever is there: bullet holes, dirt, posters, blood. They bend around corners and over bumps.

    let hole = g.decal_make(g.picture("hole.png"))
    if g.solids.ray(...) is .Some(hit) { holes.push(games.Decal { place: hit.place, way: hit.normal, w: 0.2, h: 0.2, turn: chance }) }
    for d in holes { g.decal(hole, d) }                               // in each picture, as with everything

Where two overlap, the one whose `decal_make` came later lies on top. They lie on still things and on figures with bones, on everything that is not see-through itself, and on whatever is within `deep`. Things that move away from under one leave it in the air, where it is not seen.


```blood
pub struct Decal {
    pub place: V3
    /// Away from the wall, as `normal` of a ray that hits it.
    pub way: V3 = V3 { x: 0.0, y: 1.0, z: 0.0 }
    pub w: f32 = 1.0
    pub h: f32 = 1.0
    /// How far before and behind `place` it is seen, in metres.
    pub deep: f32 = 0.3
    /// To the left, in radians. At 0 the picture stands upright on walls.
    pub turn: f32 = 0.0
    /// Less solid is fading away.
    pub tint: u32 = WHITE
    pub kind: u32 = 0x99
}
```

The model of a picture that lies on others. `lit: false` gives it its own colour without light.

```blood
pub fn Game.decal_make(mut g: Game, sheet: Sheet, lit: bool = true) -> Model needs { Card, std.Unsafe }
```

```blood
pub fn Game.decal(mut g: Game, m: Model, d: Decal)
```

In [`games/decal.blood`](../../games/decal.blood).
