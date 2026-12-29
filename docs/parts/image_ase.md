# image_ase

Drawings straight from Aseprite (`.aseprite`, `.ase`), without saving them as a sheet first.

    let hero = g.load_drawing("hero.aseprite")
    let run = hero.tag("run")                                        // the tags of the drawing
    while g.next() {
        g.draw(hero.at(run, g.time).at(x, y))                        // each picture as long as the drawing says
        g.show()
    }

Hidden layers are left out, and how solid layers are is kept. All ways of mixing layers count as the normal one, and layers of tiles are not read.


```blood
pub struct DrawnTag { pub name: str, pub from: u64, pub to: u64, pub back: bool = false, pub there_and_back: bool = false }
```

What stands in the file: all pictures in the same size, and how many seconds each one is shown.

```blood
pub struct DrawnFile { pub w: u32, pub h: u32, pub frames: Vec<Image> = [], pub times: Vec<f32> = [], pub tags: Vec<DrawnTag> = [] }
```

The same on the card.

```blood
pub struct Drawing { pub cuts: Vec<Cut> = [], pub times: Vec<f32> = [], pub tags: Vec<DrawnTag> = [] }
```

```blood
pub fn DrawnFile.aseprite(b: [u8]) -> DrawnFile fails { BadFile }
```

Loads a drawing. One that is missing or broken becomes a pink picture, and the reason is written out.

```blood
pub fn Game.load_drawing(mut g: Game, name: str, soft: bool = false) -> Drawing needs { Machine }
```

The tag of that name, or all pictures when there is none.

```blood
pub fn Drawing.tag(d: Drawing, name: str) -> DrawnTag
```

How long a tag takes until it begins anew.

```blood
pub fn Drawing.long(d: Drawing, t: DrawnTag) -> f32
```

The picture of a tag after so many seconds, round and round. With `once` it stays at the last one.

```blood
pub fn Drawing.at(d: Drawing, t: DrawnTag, seconds: f64, once: bool = false) -> Cut
```

In [`games/image_ase.blood`](../../games/image_ase.blood).
