# scene_ui_list

Lists that roll, choices and menus. See `scene_ui.blood`.

    let y = ui.roll(mut g, "files", a, rows.to_f32() * 24.0f32)                    // where the first row stands now
    for i in 0..rows { if ui.row(mut g, "file $i", games.area(a.x, y + i.to_f32() * 24.0f32, a.w, 24.0), i == chosen) { chosen = i } }
    ui.roll_end(mut g)

    if ui.choice(mut g, "kind", a, ["Still", "Moving"], mut kind) { ... }          // `kind` is a number from 0
    if ui.button(mut g, "Add", b) { ui.open("add", b.x, b.y + b.h, ["Box", "Ball"]) }
    if ui.picked("add") is .Some(n) { ... }                                        // in the picture after it was chosen


Opens a menu. A line "-" is a stroke, "Undo|Ctrl Z" has its key at the right, and one that begins with "~" cannot be chosen.

```blood
pub fn Ui.open(mut u: Ui, name: str, x: f32, y: f32, lines: [str], wide: f32 = 0.0, now: Option<u64> = .None)
```

The line that was chosen, once.

```blood
pub fn Ui.picked(mut u: Ui, name: str) -> Option<u64>
```

One of several. True when another one was chosen.

```blood
pub fn Ui.choice(mut u: Ui, mut g: Game, name: str, a: Area, lines: [str], mut now: u64, mixed: bool = false) -> bool
```

Several buttons in one, of which one is on. True when another one was pressed.

```blood
pub fn Ui.tabs(mut u: Ui, mut g: Game, name: str, a: Area, lines: [str], mut now: u64) -> bool
```

The surface of a row in a list. True when it was clicked.

```blood
pub fn Ui.row(mut u: Ui, mut g: Game, name: str, a: Area, chosen: bool) -> bool
```

Begins a list that is `high` units high in all and rolls within `a`. Gives where its top stands.

```blood
pub fn Ui.roll(mut u: Ui, mut g: Game, name: str, a: Area, high: f32) -> f32
```

For a list whose height is only known after it was drawn: tell it then, and ask for it the next time.

```blood
pub fn Ui.rolls_high(mut u: Ui, name: str, high: f32)
```

```blood
pub fn Ui.rolled_high(u: Ui, name: str) -> f32
```

```blood
pub fn Ui.roll_end(mut u: Ui, mut g: Game)
```

Rolls so that the part from `top` to `bottom` of the list is seen.

```blood
pub fn Ui.roll_to(mut u: Ui, name: str, a: Area, top: f32, bottom: f32)
```

In [`games/scene_ui_list.blood`](../../games/scene_ui_list.blood).
