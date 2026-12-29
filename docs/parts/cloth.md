# cloth

Cloth: flags, curtains, capes. It hangs, waves in the wind, and lies on balls and the floor.

    let flag = games.Cloth.new(1.5, 1.0, 25u32, 17u32, games.v3(0.0, 3.0, 0.0))
    flag.hold_side()                                                 // or hold_top(), or flag.held[i] = true
    let shown = g.model_in(flag.mesh(), games.Paint { both_sides: true })
    while g.next() {
        flag.wind = games.v3(4.0, 0.0, 1.0)
        flag.step(g.step)
        g.model_change(shown, flag.mesh())
        g.solid(shown, games.Solid { place: games.V3 {} })
    }

`model_change` is for any shape that bends by itself. Once in a picture for each model.


```blood
pub struct Cloth {
    pub across: u32
    pub down: u32
    pub points: Vec<V3>
    /// Those that stay where they are put.
    pub held: Vec<bool>
    pub wind: V3 = V3 {}
    pub pull: V3 = V3 { x: 0.0, y: -9.81, z: 0.0 }
    /// How stiff it is: rounds of putting its threads right.
    pub rounds: u32 = 8
    /// How much of its speed the air takes in a second, about.
    pub drag: f32 = 0.6
    /// Balls it lies on, with a radius each, and the height of the floor.
    pub balls: Vec<(V3, f32)> = []
    pub floor: f32 = -1000000.0
}
```

Its upper left corner is at `place`. It goes along x, and from there along `along`: down as a curtain hangs, or `games.v3(0.0, 0.0, 1.0)` to lie flat.

```blood
pub fn Cloth.new(w: f32, h: f32, across: u32, down: u32, place: V3, along: V3 = V3
```

```blood
pub fn Cloth.hold_top(mut c: Cloth)
```

```blood
pub fn Cloth.hold_side(mut c: Cloth)
```

```blood
pub fn Cloth.step(mut c: Cloth, step: f32)
```

```blood
pub fn Cloth.mesh(c: Cloth) -> Mesh
```

Gives a model other corners, as many as before, for the picture that is being made.

```blood
pub fn Game.model_change(mut g: Game, model: Model, mesh: Mesh) needs { Card, std.Unsafe }
```

In [`games/cloth.blood`](../../games/cloth.blood).
