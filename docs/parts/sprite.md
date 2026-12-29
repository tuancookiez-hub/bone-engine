# sprite

Sprites: a part of a sheet at a place, with everything that can be said about how it is shown.

    let hero = sheet.cell(3, 16u32, 16u32)                          // the fourth picture of a sheet of 16 by 16 dots each
    g.draw(hero.at(200.0, 300.0))
    g.draw(games.Sprite { cut: hero, x: 260.0, y: 300.0, w: 64.0, h: 64.0, flip_x: true, anchor_y: 1.0 })

What stands in front is drawn last. When that depends on the place, collect sprites in `Layers`:

    layers.add(games.Sprite { cut: tree, x, y, anchor_y: 1.0, depth: y })
    g.draw_layers(mut layers)

For tens of thousands push into `g.pictures` yourself, after `g.on(sheet)`: that is quicker still.


A part of a sheet, `w` by `h` dots.

```blood
pub struct Cut { pub sheet: Sheet, pub from: u32, pub to: u32, pub w: f32, pub h: f32 }
```

A part of a sheet, in dots from its left upper corner.

```blood
pub fn Sheet.cut(s: Sheet, x: u32, y: u32, w: u32, h: u32) -> Cut
```

All of it.

```blood
pub fn Sheet.whole(s: Sheet) -> Cut
```

Number `n` of a sheet of equal squares, counted row by row from 0. `gap` between them and `margin` around them, in dots.

```blood
pub fn Sheet.cell(s: Sheet, n: u64, w: u32, h: u32, gap: u32 = 0, margin: u32 = 0) -> Cut
```

A part of a part, in dots from the left upper corner of `c`.

```blood
pub fn Cut.part(c: Cut, x: u32, y: u32, w: u32, h: u32) -> Cut
```

A sprite of it in its own size, with its middle there.

```blood
pub fn Cut.at(c: Cut, x: f32, y: f32, tint: u32 = 0xffffffff) -> Sprite
```

```blood
pub struct Sprite {
    pub cut: Cut
    pub x: f32
    pub y: f32
    /// 0: as many as it has dots.
    pub w: f32 = 0.0
    pub h: f32 = 0.0
    /// To the right, in radians, around the anchor.
    pub turn: f32 = 0.0
    pub tint: u32 = 0xffffffff
    /// Mirrored at the anchor.
    pub flip_x: bool = false
    pub flip_y: bool = false
    /// Which point of it is at `x`, `y`: 0 is left or above, 1 right or below.
    pub anchor_x: f32 = 0.5
    pub anchor_y: f32 = 0.5
    /// For `Layers`: what has more stands in front.
    pub depth: f32 = 0.0
}
```

The same tint, but adding light to what is behind it instead of covering it. Costs nothing extra.

```blood
pub fn glow(tint: u32) -> u32
```

```blood
pub fn Sprite.picture(s: Sprite) -> Picture
```

Whether anything of a picture can be seen.

```blood
pub fn Sight.shows(s: Sight, p: Picture) -> bool
```

Draws one sprite, unless it lies outside of what is seen.

```blood
pub fn Game.draw(mut g: Game, s: Sprite)
```

How many dots at each side of an image keep their size when the image is stretched.

```blood
pub struct Edges { pub left: u32, pub top: u32, pub right: u32, pub bottom: u32 }
```

An image stretched to a rectangle around a middle, its corners and edges as they are: for panels, buttons and bubbles. `zoom`: how large a dot of the edges is.

```blood
pub fn Game.draw_panel(mut g: Game, c: Cut, edges: Edges, x: f32, y: f32, w: f32, h: f32, zoom: f32 = 1.0, tint: u32 = 0xffffffff)
```

Sprites on their way to be drawn, sorted by `depth`: less is further back, and equals stay in the order they came. Keep it, so that it takes no new memory.

```blood
pub struct Layers {
}
```

```blood
pub fn Layers.new() -> Layers
```

```blood
pub fn Layers.len(l: Layers) -> u64
```

```blood
pub fn Layers.add(mut l: Layers, s: Sprite)
```

The same for a picture made otherwise, also a shape: `layers.add_picture(games.SHAPES, games.shape(...), 3.0)`.

```blood
pub fn Layers.add_picture(mut l: Layers, sheet: Sheet, p: Picture, depth: f32)
```

Draws all that can be seen and empties it.

```blood
pub fn Game.draw_layers(mut g: Game, mut l: Layers)
```

In [`games/sprite.blood`](../../games/sprite.blood).
