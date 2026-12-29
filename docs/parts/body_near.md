# body_near

Which of very many things could touch, through `games.Grid`. Sizes may differ: large ones are looked up by the squares they cover.

    near.clear()
    for s in shapes { near.add(s) }
    near.build()
    for p in near.pairs { if games.meet(shapes[p.a.to_u64()], shapes[p.b.to_u64()]) is .Some(m) { ... } }

`games.Bodies` does this by itself.


The upright box around a thing. In 3D `z` and `rz` say how high it is and reaches. Two are a pair when each one's `meets` has a bit of the other's `layer`, and not both are `still`.

```blood
pub struct Reach { pub x: f32, pub y: f32, pub rx: f32, pub ry: f32, pub layer: u32 = 1, pub meets: u32 = 0xffffffff, pub still: bool = false, pub z: f32 = 0.0, pub rz: f32 = 1.0e30 }
```

```blood
pub struct Pair { pub a: u32, pub b: u32 }
```

```blood
pub struct Near {
    /// The numbers are those in the order of `add`.
    pub pairs: Vec<Pair> = []
    pub all: Vec<Reach> = []
}
```

```blood
pub fn Near.new() -> Near
```

```blood
pub fn Near.clear(mut n: Near)
```

```blood
pub fn Near.add(mut n: Near, s: Shape, layer: u32 = 1, meets: u32 = 0xffffffff, still: bool = false)
```

Finds all pairs. No new memory once it has grown.

```blood
pub fn Near.build(mut n: Near)
```

The numbers of all things whose box may touch this one, as of the last `build`. Added to `out`.

```blood
pub fn Near.ask(n: Near, left: f32, top: f32, right: f32, bottom: f32, mut out: Vec<u32>)
```

In [`games/body_near.blood`](../../games/body_near.blood).
