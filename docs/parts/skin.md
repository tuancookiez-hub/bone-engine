# skin

Figures with bones: which animation runs, how one goes over into the next, and where that puts every bone. Only calculates.

    let walk = g.motion(fox, "Walk")
    let m = games.Mover.new()
    while g.next() {
        m.play(if g.steer().0 != 0.0f32 { walk } else { stand }, 0.3)     // the same one again changes nothing
        m.step(g.step)
        g.show_moving(fox, m, place)
        g.show()
    }

How animations are laid over each other, walked and run at once, or only played on the arms: `games/skin_move.blood`. Looking, reaching and standing: `games/skin_reach.blood`.


Moves, turns and stretches a place: three rows of four numbers. The card reads these 48 bytes as they are.

```blood
pub struct SkinMatrix {
    pub a: [f32; 4] = [1.0, 0.0, 0.0, 0.0]
    pub b: [f32; 4] = [0.0, 1.0, 0.0, 0.0]
    pub c: [f32; 4] = [0.0, 0.0, 1.0, 0.0]
}
```

Stretched first, then turned, then moved.

```blood
pub fn SkinMatrix.of(place: V3, q: Spin, s: V3) -> SkinMatrix
```

First `q`, then `p`.

```blood
pub fn SkinMatrix.after(p: SkinMatrix, q: SkinMatrix) -> SkinMatrix
```

```blood
pub fn SkinMatrix.put(m: SkinMatrix, p: V3) -> V3
```

```blood
pub fn SkinMatrix.place(m: SkinMatrix) -> V3
```

Less than 0 when it turns things inside out, as a mirror does.

```blood
pub fn SkinMatrix.volume(m: SkinMatrix) -> f32
```

The way back. One that presses everything flat has none, and stays as it is.

```blood
pub fn SkinMatrix.back(m: SkinMatrix) -> SkinMatrix
```

Only how it turns.

```blood
pub fn SkinMatrix.spin(m: SkinMatrix) -> Spin
```

A knot in the tree of a model. Its parent stands before it in the list.

```blood
pub struct BoneKnot {
    pub parent: u32 = NO_BONE
    /// How it stands at rest in its parent.
    pub place: V3 = V3 {}
    pub spin: Spin = Spin {}
    pub size: V3 = V3 { x: 1.0, y: 1.0, z: 1.0 }
    /// The same as a matrix, for those that no animation touches.
    pub rest: SkinMatrix = SkinMatrix {}
    pub moves: bool = false
}
```

```blood
pub const NO_BONE: u32
```

What pulls corners along: a knot, and the way from the corners at rest to it.

```blood
pub struct BonePull { pub knot: u32, pub back: SkinMatrix = SkinMatrix {} }
```

Everything about how a model moves.

```blood
pub struct Bones {
    pub names: Vec<str> = []
    pub knots: Vec<BoneKnot> = []
    pub pulls: Vec<BonePull> = []
    /// The names of the other shapes that corners can melt into, as a smile, and how much of each there is at rest.
    pub melts: Vec<str> = []
    pub melted: Vec<f32> = []
}
```

One animation of a model: `g.motion(fox, "Walk")`.

```blood
pub struct Motion { pub n: u32, pub long: f32 }
```

Stands as the file has it at rest.

```blood
pub const AT_REST: Motion
```

In [`games/skin.blood`](../../games/skin.blood).
