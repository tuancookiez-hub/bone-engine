# tiles

Maps of tiles, of any size: only what is seen is looked at and drawn.

    let map = games.Tiles.new(1000, 1000, 32.0, 32.0)
    map.set(4, 7, 3u32)                       // the third tile
    g.look(cam)
    g.draw_tiles(map, cuts.view_of())         // cuts[0] is tile 1

Cut the tiles with `Image.cells` and `Painter.add_images` when the map is drawn smoothly in other sizes: then no neighbour shines in at their edges.


Marks added to the number of a tile, the same bits as in files of the Tiled editor: mirrored across, mirrored down, and both sides exchanged.

```blood
pub const TILE_FLIP_X: u32
```

```blood
pub const TILE_FLIP_Y: u32
```

```blood
pub const TILE_FLIP_SIDES: u32
```

```blood
pub struct Tiles {
    pub cols: u64
    pub rows: u64
    /// The size of one tile in the world.
    pub wide: f32
    pub high: f32
    /// Where its left upper corner is.
    pub x: f32 = 0.0
    pub y: f32 = 0.0
    /// Row by row. 0 is empty, `n` is number `n - 1` of the cuts, perhaps with marks.
    pub cells: Vec<u32>
}
```

```blood
pub fn Tiles.new(cols: u64, rows: u64, wide: f32, high: f32) -> Tiles
```

The tile there, 0 outside of the map.

```blood
pub fn Tiles.get(t: Tiles, col: u64, row: u64) -> u32
```

Outside of the map nothing happens.

```blood
pub fn Tiles.set(mut t: Tiles, col: u64, row: u64, tile: u32)
```

Column and row at a place in the world.

```blood
pub fn Tiles.at(t: Tiles, x: f32, y: f32) -> Option<(u64, u64)>
```

Draws what is seen of the map. Put all tiles of a map on one sheet, or it is drawn in many goes.

```blood
pub fn Game.draw_tiles(mut g: Game, t: Tiles, cuts: [Cut], tint: u32 = 0xffffffff)
```

In [`games/tiles.blood`](../../games/tiles.blood).
