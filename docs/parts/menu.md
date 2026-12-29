# menu

Menus that place themselves, for the mouse, fingers, the keyboard and game pads. Say in each picture what is there, and hear at once what was pressed:

    let menu = games.Menu.new()
    while g.next() {
        if paused {
            menu.begin(mut g)
            menu.title("Paused")
            if menu.button("Go on") || menu.back { paused = false }
            let _ = menu.slider("Music", mut loud)                  // 0 to 1
            let _ = menu.tick("Full screen", mut full)
            let _ = menu.choice("Language", ["English", "Deutsch"], mut language)
            menu.row()                                              // side by side until `done`. `menu.grid(3)`: three in each row
            if menu.button("Save") { ... }
            if menu.button("Quit") { ... }
            menu.done()
            menu.end(mut g)
        }
        g.show()
    }

Nothing needs a place: columns, rows and grids share the room, and the whole stands in the middle, or where `begin(mut g, x: 0.0, y: 1.0)` says: 0 is left or above, 1 right or
below. What is higher than the window rolls. Arrows, the cross and the left stick go to the nearest thing in that direction; Enter, Space or A press it; Escape or B is `menu.back`.
All looks are in one place: `menu.style = games.MenuStyle { ... }`. While the game stands still (`g.pace = 0.0`), menus go on.


```blood
pub struct MenuStyle {
    /// Of the board behind it. A tint of 0 leaves it out.
    pub board: u32 = 0xf01c1816
    pub board_round: f32 = 16.0
    pub button: u32 = 0xff38302c
    pub over: u32 = 0xff50463f
    pub down: u32 = 0xff282220
    /// What is filled in a slider or ticked, and the rim of what the keys are on.
    pub accent: u32 = 0xff4d48e5
    pub text: u32 = 0xfff2f0ee
    pub quiet: u32 = 0xffa8a09a
    pub round: f32 = 10.0
    pub high: f32 = 52.0
    /// Between two things, and around all of them.
    pub gap: f32 = 10.0
    pub inside: f32 = 24.0
    pub size: f32 = 22.0
    pub title: f32 = 40.0
    /// The font, from `g.font`. None: the first of the game.
    pub font: Option<TextStyle> = .None
    /// For players who need them larger, 1.5 for half as large again.
    pub zoom: f32 = 1.0
}
```

Where a menu stands and how wide it is.

```blood
pub struct MenuPlace { pub x: f32 = 0.5, pub y: f32 = 0.5, pub wide: f32 = 420.0, pub margin: f32 = 32.0 }
```

```blood
pub struct Menu {
    pub style: MenuStyle = MenuStyle {}
    /// Escape or B was pressed.
    pub back: bool = false
    /// Which thing the keys are on, counted from 0 among all things. Set it to begin somewhere else.
    pub on: u64 = 0
}
```

```blood
pub fn Menu.new() -> Menu
```

Before its things. `begin(mut g, x: 1.0, y: 0.0, wide: 300.0)` puts it into the right upper corner.

```blood
pub fn Menu.begin(mut m: Menu, mut g: Game, place: MenuPlace = MenuPlace
```

```blood
pub fn Menu.title(mut m: Menu, words: str)
```

Words that break into lines by themselves.

```blood
pub fn Menu.words(mut m: Menu, words: str)
```

Room, 0 for as much as between two groups.

```blood
pub fn Menu.gap(mut m: Menu, high: f32 = 0.0)
```

A picture, `high` units high and as wide as it is then.

```blood
pub fn Menu.picture(mut m: Menu, cut: Cut, high: f32)
```

True when it was pressed. `off` shows it paler, and nothing can press it.

```blood
pub fn Menu.button(mut m: Menu, words: str, off: bool = false) -> bool
```

True when the value was changed.

```blood
pub fn Menu.tick(mut m: Menu, words: str, mut on: bool) -> bool
```

Pull it, or press left and right. True while it changes.

```blood
pub fn Menu.slider(mut m: Menu, words: str, mut value: f32, low: f32 = 0.0, high: f32 = 1.0) -> bool
```

One of several, the next with each press. True when it was changed.

```blood
pub fn Menu.choice(mut m: Menu, words: str, all: [str], mut now: u64) -> bool
```

What comes until `done` stands side by side, below each other, or `across` of them in each row.

```blood
pub fn Menu.row(mut m: Menu)
```

```blood
pub fn Menu.column(mut m: Menu)
```

```blood
pub fn Menu.grid(mut m: Menu, across: u64)
```

```blood
pub fn Menu.done(mut m: Menu)
```

Whether the finger or mouse belongs to the menu, and not to the game behind.

```blood
pub fn Menu.busy(m: Menu, g: Game) -> bool
```

After its things: places all of them and draws them.

```blood
pub fn Menu.end(mut m: Menu, mut g: Game) needs { Machine }
```

In [`games/menu.blood`](../../games/menu.blood).
