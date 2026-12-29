# path_map

Ways on tile maps, in four or eight directions, with ground that is slower than other ground.

    let map = games.PathMap.of(tiles) { tile => if tile == WALL { 0.0 } else if tile == MUD { 3.0 } else { 1.0 } }    // what a tile costs; 0 is closed
    map.diagonal = false                                       // only right, left, up and down
    let way = map.find(x, y, goal_x, goal_y)                   // places in the world
    while g.next() { let (dx, dy) = way.steer(x, y); x += dx * 90.0f32 * g.step; y += dy * 90.0f32 * g.step }

For a hundred who all want to go to the same place, one map of directions costs less than a hundred ways:

    map.flow([(hero_x, hero_y)])                               // again whenever the hero has moved to another tile
    let (dx, dy) = map.toward(foe_x, foe_y)

A door that shuts: `map.set(col, row, 0.0)`, then `find` again. `map.clear_way(way, x, y)` tells whether that is needed.


```blood
pub struct PathMap {
    pub cols: u64
    pub rows: u64
    pub wide: f32
    pub high: f32
    pub x: f32 = 0.0
    pub y: f32 = 0.0
    /// What each tile costs, row by row. 1 is the least that is allowed for open ones, 0 is closed.
    pub costs: Vec<f32>
    /// Also slanting, but never between two walls that touch with their corners.
    pub diagonal: bool = true
    /// Goes straight across open ground instead of from tile to tile. Turned off, the way keeps to the middle of tiles.
    pub straight: bool = true
    /// Half the width of who walks, in the measure of the page, so that short cuts keep off the walls.
    pub thick: f32 = 0.0
}
```

```blood
pub fn PathMap.new(cols: u64, rows: u64, wide: f32 = 1.0, high: f32 = 1.0) -> PathMap
```

From a map of tiles. The marks for mirrored tiles are taken off before you are asked.

```blood
pub fn PathMap.of(t: Tiles, cost: |u32| -> f32) -> PathMap
```

```blood
pub fn PathMap.set(mut m: PathMap, col: u64, row: u64, cost: f32)
```

```blood
pub fn PathMap.cost(m: PathMap, col: u64, row: u64) -> f32
```

The middle of a tile.

```blood
pub fn PathMap.middle(m: PathMap, n: u32) -> V3
```

A way from one place in the world to another. When the goal is closed, it leads to the open tile beside it.

```blood
pub fn PathMap.find(mut m: PathMap, x: f32, y: f32, to_x: f32, to_y: f32) -> PathWay
```

Whether what is left of a way is still free. Ask it after a tile was closed, or now and then.

```blood
pub fn PathMap.clear_way(m: PathMap, way: PathWay, x: f32, y: f32) -> bool
```

Works out for every tile how far it is to the nearest of these places, for `toward`.

```blood
pub fn PathMap.flow(mut m: PathMap, goals: [(f32, f32)])
```

The direction to the goals of the last `flow`, of length 1. 0, 0 on the goal's own tile, and where no way leads to it.

```blood
pub fn PathMap.toward(m: PathMap, x: f32, y: f32) -> (f32, f32)
```

In [`games/path_map.blood`](../../games/path_map.blood).
