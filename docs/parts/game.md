# game

A window with moving pictures in it: what a game sees.

    let g = games.Game.open("My game", 1280, 720)
    while g.next() {
        g.pictures.push(games.Picture { x: 100.0, y: 100.0, w: 64.0, h: 64.0, turn: 0.0, tint: games.WHITE, from, to })
        g.show()
    }


One picture on the page. The card reads these 32 bytes as they are.

```blood
pub struct Picture {
    /// Its middle.
    pub x: f32
    pub y: f32
    pub w: f32
    pub h: f32
    /// Turned to the right, in radians.
    pub turn: f32
    /// Red in the lowest byte, then green, blue and how solid it is; colours multiplied by that.
    pub tint: u32
    /// Which part of the sheet: left and top, then right and bottom, from 0 to 65535, the first of each in the lower half.
    pub from: u32
    pub to: u32
}
```

A finished image: blue in the lowest byte, then green and red.

```blood
pub struct Shot { pub w: u32, pub h: u32, pub dots: Vec<u32> }
```

How much a page grows or shrinks to fit into a window.

```blood
pub fn fit(w: f32, h: f32, wide: f32, high: f32) -> f32
```

What a screen of another shape than the page shows. The middle of the page is always in the middle of the screen.

```blood
pub enum PageFit {
    /// All of the page, and more of the world beside it: `g.screen` tells how much.
    Whole
    /// Nothing but the page. Two of its edges are cut off, so what matters belongs into `g.safe`.
    Fill
    /// All of its width, or all of its height, whatever becomes of the other.
    Wide
    High
}
```

```blood
pub fn page_zoom(how: PageFit, w: f32, h: f32, wide: f32, high: f32) -> f32
```

A part of a sheet of `w` by `h` dots, for `Picture.from` and `to`.

```blood
pub fn part(x: u32, y: u32, wide: u32, high: u32, w: u32, h: u32) -> (u32, u32)
```

```blood
pub const WHITE: u32
```

A tint from red, green, blue and how solid, each from 0 to 1.

```blood
pub fn tint(r: f32, g: f32, b: f32, solid: f32 = 1.0) -> u32
```

What the finger or the mouse does, in places on the page. With several fingers this is the first one; all of them are in `Game.fingers`.

```blood
pub struct Touch { pub x: f32 = 0.0, pub y: f32 = 0.0, pub down: bool = false, pub began: bool = false, pub ended: bool = false }
```

```blood
pub struct Game {
    pub wide: f32
    pub high: f32
    /// Seconds since the last picture, and since the start.
    pub step: f32 = 0.0
    pub time: f64 = 0.0
    /// How fast everything goes that counts with `step`: 0.3 is slow motion, 0 stands still. Menus use `real_step`, which goes on.
    pub pace: f32 = 1.0
    pub real_step: f32 = 0.0
    pub real_time: f64 = 0.0
    /// The most pictures a second, 0 for as many as the screen shows: `games/phone_feel.blood`.
    pub limit: u32 = 0
    /// Which pictures stay packed on the card: `games/packed.blood`.
    pub pack: Packing = .Never
    /// What the player can do, and with which keys: `games/actions.blood`.
    pub actions: Actions = Actions {}
    /// How far the mouse moved since the last picture while it is held: `games/window_game.blood`.
    pub mouse_dx: f32 = 0.0
    pub mouse_dy: f32 = 0.0
    /// Files that were let go over the window since the last picture.
    pub dropped: Vec<str> = []
    pub touch: Touch = Touch {}
    /// Everything that touches the screen, and on the PC the pressed mouse: `games/fingers.blood`.
    pub fingers: Vec<Finger> = []
    /// The stick and buttons on the screen, for phones: `games/thumbs.blood`. None at first.
    pub thumbs: Thumbs = Thumbs { stick: false }
    /// The key that was pressed since the last picture, as Windows counts them, or 0.
    pub key: u32 = 0
    /// Every key and mouse button: `g.pressed`, `g.held`, `g.released` in `games/keys.blood`.
    pub keys: Keys = Keys.new()
    /// How many clicks the mouse wheel was turned since the last picture, away from the hand is more than 0. Touch pads give parts of a click.
    pub wheel: f32 = 0.0
    /// Four game pads, whether they are there or not.
    pub pads: [Pad; 4] = [Pad {}, Pad {}, Pad {}, Pad {}]
    /// Draw into this, then `show`.
    pub pictures: Vec<Picture> = []
    /// What can be seen of the page, or of the world after `look`. What lies outside need not be drawn.
    pub seen: Sight = Sight {}
    /// How the page lies on a screen of another shape, what of it can be seen, and what of that is free of the camera's notch, round corners and system bars.
    pub fit: PageFit = .Whole
    pub screen: Sight = Sight {}
    pub safe: Sight = Sight {}
    /// Phones: true for one picture when the game goes out of sight, the moment to save. `next` then waits until it is seen again, which `came_back` tells.
    pub leaving: bool = false
    pub came_back: bool = false
    pub back: (f32, f32, f32)
    pub painter: Painter
    /// The world in 3D: `games/solid.blood`.
    pub space: Space = Space {}
    /// Words, sound and pictures of the game itself: `games/start.blood`.
    pub kit: Kit = Kit {}
    /// Go before other programs also while another window has the keyboard, for measuring.
    pub eager: bool = false
    /// Everything that counts with `step` stands still: `games/replay.blood`.
    pub halted: bool = false
}
```

Opens a window whose inside is `w` by `h` dots, on a page of the same size. `waits` as in `Painter.open`. One that does not wait leaves the keyboard where it was.

```blood
pub fn Game.open(title: str, w: u32, h: u32, waits: bool = true) -> Game needs { Os, Card, std.Unsafe }
```

Reads what happened, and starts the next picture. False once the window is closed.

```blood
pub fn Game.next(mut g: Game) -> bool needs { Os, Card, Audio, std.Unsafe, std.sys.Fs }
```

Shows everything that was drawn since `next`.

```blood
pub fn Game.show(mut g: Game) needs { Machine }
```

Shows it and gives the image back, for checking.

```blood
pub fn Game.shot(mut g: Game) -> Option<Shot> needs { Card, std.Unsafe, std.tasks.Tasks }
```

```blood
pub fn Game.close(g: Game) needs { Os, Card }
```

The image as a BMP file.

```blood
pub fn Shot.bmp(s: Shot) -> std.bytes.Bytes
```

In [`games/game.blood`](../../games/game.blood).
