# tiles_file

Maps made with the editors Tiled (`.tmj` or `.json`) and LDtk (`.ldtk`).

    let map = g.load_map("maps/yard.tmj")
    let cuts = g.map_cuts(map)                                       // the pictures of all its tiles
    for t in map.things { if t.kind == "Coin" { put_coin(t.x, t.y) } }
    while g.next() {
        g.look(cam)
        for l in map.layers { if l.shown { g.draw_tiles(l.tiles, cuts.view_of()) } }
        g.show()
    }

Tiled: save with the tilesets embedded in the map and the layers as CSV or as Base64 without compression; endless maps are not read. LDtk: name the level, or the first one is taken; levels in files of their
own are not read. Pictures are looked for beside the map.


Something that was put on the map and is no tile: `kind` is its class, `notes` what was written to it.

```blood
pub struct MapThing { pub id: str = "", pub kind: str = "", pub name: str = "", pub layer: str = "", pub x: f32 = 0.0, pub y: f32 = 0.0, pub w: f32 = 0.0, pub h: f32 = 0.0, pub turn: f32 = 0.0, pub notes: Vec<(str, str)> = [] }
```

```blood
pub fn MapThing.note(t: MapThing, name: str) -> Option<str>
```

```blood
pub struct MapLayer { pub name: str, pub tiles: Tiles, pub shown: bool = true }
```

A picture with tiles, whose first one has the number `first` on the map.

```blood
pub struct MapSet { pub first: u32, pub count: u32, pub picture: str, pub wide: u32, pub high: u32, pub gap: u32 = 0, pub margin: u32 = 0 }
```

```blood
pub struct MapFile {
    /// From the back to the front.
    pub layers: Vec<MapLayer> = []
    pub things: Vec<MapThing> = []
    pub sets: Vec<MapSet> = []
    pub wide: f32 = 0.0
    pub high: f32 = 0.0
}
```

```blood
pub fn MapFile.layer(m: MapFile, name: str) -> Option<u64>
```

Reads a map of Tiled.

```blood
pub fn MapFile.tiled(b: [u8]) -> MapFile fails { BadFile }
```

Reads one level of a file of LDtk, the first one for "".

```blood
pub fn MapFile.ldtk(b: [u8], level: str = "") -> MapFile fails { BadFile }
```

Reads a map from the game's files. One that is missing or broken is empty, and the reason is written out. `level`: for LDtk.

```blood
pub fn Game.load_map(g: Game, name: str, level: str = "") -> MapFile needs { Machine }
```

Loads the pictures and cuts them, in the order in which the map counts them: for `draw_tiles`.

```blood
pub fn Game.map_cuts(mut g: Game, m: MapFile, soft: bool = false) -> Vec<Cut> needs { Machine }
```

In [`games/tiles_file.blood`](../../games/tiles_file.blood).
