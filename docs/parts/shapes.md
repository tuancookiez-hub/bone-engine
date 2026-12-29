# shapes

Lines, circles and rectangles, with round corners, rims and soft edges. Worked out on the card, so their edges are sharp at any size and zoom.

    g.box(200.0, 100.0, 300.0, 120.0, games.tint(0.2, 0.3, 0.5), round: 16.0)
    g.box(200.0, 100.0, 300.0, 120.0, games.WHITE, round: 16.0, rim: 3.0)
    g.circle(400.0, 300.0, 50.0, games.tint(1.0, 0.8, 0.2))
    g.line(0.0, 0.0, 400.0, 300.0, 4.0, games.WHITE)

Shapes in a row are drawn in one go. For very many, name them once with `g.on(games.SHAPES)` and push what `games.shape` gives.


```blood
pub const SHAPES: Sheet
```

All in the units of the page or the world. `rim` 0 is filled, otherwise only an edge of that width is drawn, inside of the shape. `soft` is how wide the edge fades, for shadows and light. `turn` as in `Picture`.

```blood
pub struct ShapeLook { pub round: f32 = 0.0, pub rim: f32 = 0.0, pub soft: f32 = 0.0, pub turn: f32 = 0.0 }
```

A rectangle around a middle, as a picture that belongs to `SHAPES`.

```blood
pub fn shape(x: f32, y: f32, w: f32, h: f32, tint: u32, look: ShapeLook) -> Picture
```

A line with round ends, `thick` wide.

```blood
pub fn shape_line(x: f32, y: f32, to_x: f32, to_y: f32, thick: f32, tint: u32) -> Picture
```

A rectangle around a middle.

```blood
pub fn Game.box(mut g: Game, x: f32, y: f32, w: f32, h: f32, tint: u32, look: ShapeLook = ShapeLook
```

```blood
pub fn Game.circle(mut g: Game, x: f32, y: f32, r: f32, tint: u32, look: ShapeLook = ShapeLook
```

```blood
pub fn Game.line(mut g: Game, x: f32, y: f32, to_x: f32, to_y: f32, thick: f32, tint: u32)
```

In [`games/shapes.blood`](../../games/shapes.blood).
