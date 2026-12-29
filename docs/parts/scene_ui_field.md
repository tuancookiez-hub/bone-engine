# scene_ui_field

Fields to write in, numbers to drag, sliders and boxes to tick. See `scene_ui.blood`.

    if ui.text(mut g, "name", a, mut name) { ... }                                 // true when it was written: Enter, Tab or a click elsewhere
    if ui.number(mut g, "x", a, mut x, step: 0.05, lead: "X") { ... }              // true in every picture in which it changes
    if ui.slider(mut g, "loud", a, mut loud, 0.0, 1.0) { ... }
    if ui.tick(mut g, "Shadows", a, mut shadows) { ... }


Whether a number is being dragged: it changes bit by bit from where it was.

```blood
pub fn Ui.dragging(u: Ui) -> bool
```

A line to write. True when it was written and differs.

```blood
pub fn Ui.text(mut u: Ui, mut g: Game, name: str, a: Area, mut text: str, hint: str = "") -> bool
```

Begins to write in the field of this name, as if it had been clicked. Before the field itself; again and again does no harm.

```blood
pub fn Ui.write_in(mut u: Ui, name: str, text: str)
```

What stands in a field that is written in right now, for searching while somebody types.

```blood
pub fn Ui.text_now(u: Ui, name: str) -> Option<str>
```

```blood
pub struct UiNumber {
    /// What it changes by when the mouse goes one dot to the side.
    pub step: f32 = 0.05
    pub least: f32 = -1000000.0
    pub most: f32 = 1000000.0
    /// A letter before it, and its colour.
    pub lead: str = ""
    pub lead_tint: u32 = 0
    pub unit: str = ""
    pub digits: u64 = 3
    /// The chosen things differ here.
    pub mixed: bool = false
}
```

A number that is dragged to the side, or clicked and written. Shift goes finer, Ctrl coarser. True when it changed.

```blood
pub fn Ui.number(mut u: Ui, mut g: Game, name: str, a: Area, mut v: f32, how: UiNumber = UiNumber
```

A number between two ends, on a line, and written out behind it. True when it changed.

```blood
pub fn Ui.slider(mut u: Ui, mut g: Game, name: str, a: Area, mut v: f32, least: f32, most: f32, mixed: bool = false) -> bool
```

A box to tick, with its words. True when it changed.

```blood
pub fn Ui.tick(mut u: Ui, mut g: Game, words: str, a: Area, mut on: bool, name: str = "") -> bool
```

In [`games/scene_ui_field.blood`](../../games/scene_ui_field.blood).
