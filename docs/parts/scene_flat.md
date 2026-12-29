# scene_flat

The 2D things of a scene: pictures, shapes, words and maps, in the order of their depth, which adds up along the tree, and then of the tree.


Draws them as `c` sees them. Afterwards places are places on the page again.

```blood
pub fn Game.show_flats(mut g: Game, mut l: Level, c: Camera) needs { Machine }
```

How many tiles a picture holds.

```blood
pub fn scene_tile_count(cut: Cut, w: u32, h: u32) -> u64
```

The picture of a flat thing or a map, when it has one.

```blood
pub fn Level.cut(l: Level, i: u64) -> Option<Cut>
```

In [`games/scene_flat.blood`](../../games/scene_flat.blood).
