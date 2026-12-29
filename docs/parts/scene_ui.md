# scene_ui

Panels, buttons, fields and lists for tools and menus. Nothing is kept by the program: each picture it says again what is there, and hears what happened.

    let ui = games.Ui.new(mut g)
    while g.next() {
        ui.begin(mut g)
        ui.panel(mut g, games.area(0.0, 0.0, 260.0, g.high))
        if ui.button(mut g, "Start", games.area(12.0, 12.0, 120.0, 28.0), red: true) { start() }
        if ui.number(mut g, "speed", games.area(12.0, 52.0, 120.0, 26.0), mut speed, step: 0.1) { ... }      // drag it, or click and type
        if ui.free() { shoot_at(g.touch) }       // the mouse is not on a panel
        ui.end(mut g)
        g.show()
    }

Fields are in `scene_ui_field.blood`, lists that roll, choices and menus in `scene_ui_list.blood`, colours in `scene_ui_colour.blood`.
A name must not be given twice in one picture, or both are pressed at once.


A rectangle by its left upper corner.

```blood
pub struct Area { pub x: f32 = 0.0, pub y: f32 = 0.0, pub w: f32 = 0.0, pub h: f32 = 0.0 }
```

```blood
pub fn area(x: f32, y: f32, w: f32, h: f32) -> Area
```

```blood
pub fn Area.holds(a: Area, x: f32, y: f32) -> bool
```

Smaller by so much on each side.

```blood
pub fn Area.inside(a: Area, by: f32) -> Area
```

Part `n` of `of` equal ones side by side.

```blood
pub fn Area.column(a: Area, n: u64, of: u64, gap: f32 = 6.0) -> Area
```

What both have in common.

```blood
pub fn Area.and(a: Area, b: Area) -> Area
```

The colours, all from `games.tint`.

```blood
pub struct UiTone {
    pub panel: u32
    pub field: u32
    pub over: u32
    pub line: u32
    pub text: u32
    pub quiet: u32
    pub red: u32
    pub red_over: u32
    /// Behind a chosen row.
    pub chosen: u32
}
```

```blood
pub fn UiTone.bone() -> UiTone
```

Signs of the font "Segoe MDL2 Assets", which every Windows since 10 has.

```blood
pub const SIGN_ADD: u32
```

```blood
pub const SIGN_CLOSE: u32
```

```blood
pub const SIGN_CHECK: u32
```

```blood
pub const SIGN_DOWN: u32
```

```blood
pub const SIGN_RIGHT: u32
```

```blood
pub const SIGN_SEARCH: u32
```

```blood
pub struct Ui {
    pub tone: UiTone = UiTone.bone()
    pub x: f32 = 0.0
    pub y: f32 = 0.0
    pub down: bool = false
    pub began: bool = false
    pub ended: bool = false
    pub wheel: f32 = 0.0
    /// While true, only what stands between `above` and `above_end` can be reached: for a question over everything.
    pub question: bool = false
    /// Letters that were typed since the last picture. `begin` fills it with what Windows says the keys mean.
    pub typed: str = ""
    /// Letters from elsewhere, for the next `begin`.
    pub given: str = ""
}
```

Loads its fonts. `scale` is how many dots of the screen one unit has, `games.ui_scale()` for what Windows is set to.

```blood
pub fn Ui.new(mut g: Game, scale: f32 = 1.0) -> Ui needs { Machine }
```

How large Windows shows things, 1.5 for 150 %.

```blood
pub fn ui_scale() -> f32 needs { Os }
```

Makes the page as large as the inside of the window, so that a larger window shows more and not larger things.

```blood
pub fn Game.fill_window(mut g: Game, scale: f32 = 1.0)
```

Before anything else of the picture.

```blood
pub fn Ui.begin(mut u: Ui, mut g: Game) needs { Os, std.Unsafe }
```

After everything else: menus and hints lie over all.

```blood
pub fn Ui.end(mut u: Ui, mut g: Game) needs { Os, std.Unsafe }
```

Whether the mouse can reach something here: it is not under a menu, a question or outside of a rolling list.

```blood
pub fn Ui.reaches(u: Ui, a: Area) -> bool
```

Whether the mouse belongs to what lies behind the panels.

```blood
pub fn Ui.free(u: Ui) -> bool
```

Whether the keys write into a field now.

```blood
pub fn Ui.writing(u: Ui) -> bool
```

Whether a menu, a choice or a question is open.

```blood
pub fn Ui.busy(u: Ui) -> bool
```

What is drawn from here to `above_end` can be reached while there is a `question`.

```blood
pub fn Ui.above(mut u: Ui)
```

```blood
pub fn Ui.above_end(mut u: Ui)
```

```blood
pub fn Ui.fill(u: Ui, mut g: Game, a: Area, tint: u32, round: f32 = 0.0)
```

```blood
pub fn Ui.frame(u: Ui, mut g: Game, a: Area, tint: u32, round: f32 = 0.0, wide: f32 = 1.0)
```

A surface that the mouse does not go through.

```blood
pub fn Ui.panel(mut u: Ui, mut g: Game, a: Area)
```

How wide words are.

```blood
pub fn Ui.wide(u: Ui, mut g: Game, words: str, strong: bool = false) -> f32
```

`tint` 0 is the usual one.

```blood
pub struct UiSay { pub side: TextSide = .Left, pub strong: bool = false, pub tint: u32 = 0 }
```

Words on one line in the middle of the height of `a`. What does not fit ends with three points.

```blood
pub fn Ui.say(u: Ui, mut g: Game, words: str, a: Area, how: UiSay = UiSay
```

A sign in the middle of `a`.

```blood
pub fn Ui.sign(u: Ui, mut g: Game, sign: u32, a: Area, tint: u32)
```

Everything drawn until `cut_end` is only seen within `a`, and only reached there.

```blood
pub fn Ui.cut(mut u: Ui, g: Game, a: Area)
```

```blood
pub fn Ui.cut_end(mut u: Ui, mut g: Game)
```

Cuts off what lies outside of `a`, of all pictures from number `first` on. Turned ones and thin lines vanish when their middle is outside.

```blood
pub fn Game.cut_since(mut g: Game, first: u64, a: Area)
```

Whether `a` was clicked: the mouse went down on it and up on it. `name` tells it from others.

```blood
pub fn Ui.click(mut u: Ui, name: str, a: Area) -> bool
```

Whether the mouse is held on something that it went down on.

```blood
pub fn Ui.sunk(u: Ui, name: str) -> bool
```

Shows a hint when the mouse rests on `a`.

```blood
pub fn Ui.hint(mut u: Ui, a: Area, words: str)
```

The middle of the thing with this name, as of this picture.

```blood
pub fn Ui.where_is(u: Ui, name: str) -> Option<(f32, f32)>
```

```blood
pub struct UiButton {
    /// A sign before the words, or alone.
    pub sign: u32 = 0
    /// Chosen, as a tool that is in the hand.
    pub on: bool = false
    pub off: bool = false
    pub red: bool = false
    /// Without a surface until the mouse is on it.
    pub quiet: bool = false
    pub left: bool = false
    pub hint: str = ""
    /// When two buttons have the same words.
    pub name: str = ""
}
```

```blood
pub fn Ui.button(mut u: Ui, mut g: Game, words: str, a: Area, how: UiButton = UiButton
```

In [`games/scene_ui.blood`](../../games/scene_ui.blood).
