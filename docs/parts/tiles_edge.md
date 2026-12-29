# tiles_edge

Tiles that choose their own edges: say only where there is ground, and the right borders and corners come by themselves.

    let ground = games.Tiles.new(200, 100, 32.0, 32.0)              // 1 where there is grass, 0 where not
    let shown = games.Tiles.new(200, 100, 32.0, 32.0)
    shown.edges(ground, 1u32, 1u32)                                  // 16 tiles from the first of the cuts on
    ground.set(4, 7, 1u32)
    shown.edges_near(ground, 1u32, 1u32, 4, 7)                       // only around the one that changed

With 16 tiles, the number of a tile is the sum of the sides where the same ground goes on: 1 above, 2 right, 4 below, 8 left. So tile 0 stands alone and 15 lies in the middle.
With `corners: true` there are 47, which also know inner corners. The sums are then 1 above, 2 above right, 4 right, 8 below right, 16 below, 32 below left, 64 left, 128 above left,
where a corner only counts when both sides beside it do; the 47 sums that are possible stand on the sheet from the smallest to the largest.


```blood
pub struct EdgeRule {
    pub corners: bool = false
    /// What lies outside of the map counts as the same ground.
    pub outside: bool = true
}
```

Which of the 16 or 47 pictures fits there, from 0 on.

```blood
pub fn Tiles.edge(ground: Tiles, kind: u32, col: u64, row: u64, rule: EdgeRule = EdgeRule
```

Puts the right tile wherever `ground` has this kind, and leaves everything else as it is. `first`: the number of the first of the 16 or 47 tiles.

```blood
pub fn Tiles.edges(mut t: Tiles, ground: Tiles, kind: u32, first: u32, rule: EdgeRule = EdgeRule
```

The same for one place and the eight around it, after `ground` was changed there. What is no longer this ground becomes empty.

```blood
pub fn Tiles.edges_near(mut t: Tiles, ground: Tiles, kind: u32, first: u32, col: u64, row: u64, rule: EdgeRule = EdgeRule
```

In [`games/tiles_edge.blood`](../../games/tiles_edge.blood).
