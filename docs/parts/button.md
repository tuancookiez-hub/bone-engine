# button

Buttons and panels in the game, drawn as plain pictures.

    let menu = games.Buttons.new()
    let _ = menu.add(games.Button { panel: true, ..games.Button.new(640.0, 360.0, 400.0, 300.0) })
    let play = menu.add(games.Button.new(640.0, 320.0, 240.0, 64.0))
    let quit = menu.add(games.Button.new(640.0, 400.0, 240.0, 64.0))

    let pressed = menu.update(g.touch)                       // once for each picture
    if pressed == .Some(play) { scene.go(.Play) }
    if !menu.busy { shoot_at(g.touch) }                      // the finger is not on a button or panel
    menu.draw(mut g.pictures, white_from, white_to)          // a white part of the sheet

A button counts as pressed when the finger or mouse went down on it and is let go on it; who slides off before that has changed their mind. What was added later lies on top.
Words and symbols go over it: `menu.list[play]` tells where it is, and `menu.sunk(play)` how far it is pressed in.


```blood
pub struct Button {
    /// Its middle and size on the page.
    pub x: f32
    pub y: f32
    pub w: f32
    pub h: f32
    /// Usual, with the mouse on it, and pressed.
    pub tint: u32 = 0xff5a4638
    pub tint_over: u32 = 0xff786050
    pub tint_down: u32 = 0xff40302a
    /// A rim around it, drawn inside its size. 0: none.
    pub rim: f32 = 2.0
    pub tint_rim: u32 = 0xff9a8470
    /// Only a surface: it cannot be pressed, but what is under it cannot be reached either.
    pub panel: bool = false
    /// Shown paler, and cannot be pressed.
    pub off: bool = false
    pub hidden: bool = false
    /// Larger for the finger than for the eye, by so much on each side.
    pub reach: f32 = 0.0
}
```

```blood
pub fn Button.new(x: f32, y: f32, w: f32, h: f32) -> Button
```

```blood
pub fn Button.holds(b: Button, x: f32, y: f32) -> bool
```

```blood
pub struct Buttons {
    /// Change them at any time; the numbers are those that `add` gave.
    pub list: Vec<Button> = []
    /// Whether the finger or mouse belongs to a button or panel now, and not to the game behind.
    pub busy: bool = false
    /// On a phone nothing lies under the finger after it is lifted. With `true`, buttons only light up while they are touched.
    pub finger: bool = false
    /// The one under the mouse, and the one that is held.
    pub over: Option<u64> = .None
    pub held: Option<u64> = .None
}
```

```blood
pub fn Buttons.new() -> Buttons
```

```blood
pub fn Buttons.add(mut m: Buttons, b: Button) -> u64
```

Forgets what is held, for example when the menu is left while a finger is down. The buttons stay.

```blood
pub fn Buttons.rest(mut m: Buttons)
```

What lies on top at a place.

```blood
pub fn Buttons.at(m: Buttons, x: f32, y: f32) -> Option<u64>
```

Gives the button that was pressed.

```blood
pub fn Buttons.update(mut m: Buttons, t: Touch) -> Option<u64>
```

1 while it is pressed and the finger is on it, otherwise 0.

```blood
pub fn Buttons.sunk(m: Buttons, i: u64) -> f32
```

`from`, `to`: a white part of the sheet, or a picture of a button that is tinted.

```blood
pub fn Buttons.draw(m: Buttons, mut out: Vec<Picture>, from: u32, to: u32)
```

In [`games/button.blood`](../../games/button.blood).
