# blocks

A world of blocks on a grid, to build in and to dig in.

    let world = games.Blocks.new(64, 32, 64)                         // how many along x, y and z; each a metre wide
    world.kinds = [games.BlockKind { tint: games.tint(0.4, 0.6, 0.3) }, games.BlockKind { tint: games.tint(0.5, 0.4, 0.3) }]
    for ... { world.set(x, y, z, 1u8) }                              // the first kind; 0 is air
    while g.next() {
        if world.ray(g.space.eye.place, way, 8.0) is .Some(hit) { if g.touch.began { world.set(hit.x, hit.y, hit.z, 0u8) } }
        g.show_blocks(mut world)
        ...
    }

Only sides that can be seen are made, in pieces of 16 by 16 by 16 blocks. After a change only the pieces around it are made anew, a few in each picture. Inner corners are a little darker.
`world.mesh_near(place, 4)` is a mesh of the blocks around a place, for the ground of `games.Hulls`; `world.free(low, high)` tells whether a box fits somewhere.
Pictures: `world.sheet` is one sheet with squares side by side, and `top`, `side` and `under` of a kind say which square, counted from 0.


```blood
pub struct BlockKind { pub tint: u32 = WHITE, pub top: u32 = 0, pub side: u32 = 0, pub under: u32 = 0 }
```

```blood
pub struct Blocks {
    pub kinds: Vec<BlockKind> = []
    pub sheet: Option<Sheet> = .None
    /// How many squares the sheet has beside each other.
    pub squares: u32 = 1
    pub place: V3 = V3 {}
    pub surface: u32 = 0x99
}
```

```blood
pub fn Blocks.new(w: u64, h: u64, d: u64) -> Blocks
```

0 is air, and so is everything outside.

```blood
pub fn Blocks.get(b: Blocks, x: i64, y: i64, z: i64) -> u8
```

```blood
pub fn Blocks.set(mut b: Blocks, x: i64, y: i64, z: i64, kind: u8)
```

```blood
pub struct BlockHit { pub x: i64, pub y: i64, pub z: i64, pub far: f32, pub normal: V3 }
```

The first block along a way. One more to `normal` is the free place before it, to build there.

```blood
pub fn Blocks.ray(b: Blocks, from: V3, way: V3, reach: f32) -> Option<BlockHit>
```

Whether no block is in a box, given by its lowest and its highest corner.

```blood
pub fn Blocks.free(b: Blocks, low: V3, high: V3) -> bool
```

A mesh of all blocks at most so many away from a place, where they stand in the world.

```blood
pub fn Blocks.mesh_near(b: Blocks, place: V3, reach: i64) -> Mesh
```

`most`: how many pieces may be made anew in one picture. A new world is made at once.

```blood
pub fn Game.show_blocks(mut g: Game, mut b: Blocks, most: u64 = 4) needs { Card, std.Unsafe }
```

Gives a model another shape, with any number of corners. For shapes that change in every picture `g.model_change` is quicker. What the card still draws from is given back only some pictures later.

```blood
pub fn Game.model_again(mut g: Game, model: Model, mesh: Mesh) needs { Card, std.Unsafe }
```

In [`games/blocks.blood`](../../games/blocks.blood).
