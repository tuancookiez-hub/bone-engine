# scene_ui_colour

Choosing a colour: a field with the colour in it, and a board with all of them. See `scene_ui.blood`.

    if ui.colour(mut g, "paint", a, mut paint) { ... }         // `paint` as in a scene file: red in the lowest byte, not multiplied by how solid it is


Hue, how strong and how bright, each from 0 to 1.

```blood
pub fn ui_hsv(c: u32) -> (f32, f32, f32)
```

```blood
pub fn ui_rgb(h: f32, s: f32, v: f32) -> (f32, f32, f32)
```

A field with a colour. `solid` false: it has no say about how solid it is. True in every picture in which it changes.

```blood
pub fn Ui.colour(mut u: Ui, mut g: Game, name: str, a: Area, mut c: u32, see: bool = false, mixed: bool = false) -> bool
```

Whether the board of a colour is open and held: a change is not over yet.

```blood
pub fn Ui.choosing(u: Ui) -> bool
```

In [`games/scene_ui_colour.blood`](../../games/scene_ui_colour.blood).
