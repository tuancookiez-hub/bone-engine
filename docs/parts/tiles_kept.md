# tiles_kept

Large maps of tiles that stay on the card, in pieces of 64 by 64. Only pieces that are seen are drawn, each in one go, and only a changed one is written anew.

    let kept = games.KeptTiles.new()
    g.look(cam)
    g.show_tiles_kept(mut kept, map, cuts.view_of())                 // in place of draw_tiles
    map.set(4, 7, 3u32); kept.changed(4, 7)                          // tell it of every change, or `kept.all_changed()`

All tiles must be on one sheet; otherwise, and on Mac, iPhone and in the browser, they are drawn as by `draw_tiles`. Worth it from some thousand tiles in sight on.


```blood
pub struct KeptTiles {}
```

```blood
pub fn KeptTiles.new() -> KeptTiles
```

```blood
pub fn KeptTiles.changed(mut k: KeptTiles, col: u64, row: u64)
```

```blood
pub fn KeptTiles.all_changed(mut k: KeptTiles)
```

Gives the memory back, a few pictures later.

```blood
pub fn KeptTiles.end(mut k: KeptTiles, mut g: Game)
```

```blood
pub fn Game.show_tiles_kept(mut g: Game, mut k: KeptTiles, t: Tiles, cuts: [Cut]) needs { Card, std.Unsafe }
```

In [`games/tiles_kept.blood`](../../games/tiles_kept.blood).
