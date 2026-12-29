# window_game

The window, the mouse and what a game pad can shake.

    g.hold_mouse(.Held)                          // for looking around: `g.mouse_dx` and `g.mouse_dy` go on without an end. `.Free` gives it back
    g.full_screen(!g.is_full())
    g.title("Level 3")
    g.window_icon(games.Image.png(file)?)
    g.pointer(.Hand)
    g.shake_pad(0, 0.6, 0.2)                     // pad 0, how strongly, how many seconds
    for f in g.dropped { open(f) }               // files that were let go over the window

The mouse is let go by itself while another window has the keyboard, and held again afterwards. Phones have none of this, and there it does nothing.
Mac and Linux: holding the mouse, full screen and the title.


```blood
pub enum MouseHold {
    Free
    /// Cannot be seen, for games that draw a pointer of their own.
    Hidden
    /// Stays inside of the window, for games where the edge moves the view.
    Inside
    /// Cannot be seen and never comes to an edge. Only how it moves counts.
    Held
}
```

```blood
pub enum Pointer { Arrow, Hand, Text, Cross, Wait, Move, Across, Down, No }
```

What becomes of the mouse from now on.

```blood
pub fn Game.hold_mouse(mut g: Game, how: MouseHold)
```

```blood
pub fn Game.mouse_hold(g: Game) -> MouseHold
```

All of the screen without a border, or a window again.

```blood
pub fn Game.full_screen(mut g: Game, on: bool) needs { Os, std.Unsafe }
```

```blood
pub fn Game.is_full(g: Game) -> bool
```

The words at the top of the window.

```blood
pub fn Game.title(mut g: Game, words: str) needs { Os, std.Unsafe }
```

How large the inside of the window is, in dots of the screen.

```blood
pub fn Game.window_size(mut g: Game, w: u32, h: u32) needs { Os, std.Unsafe }
```

With a frame and a title, or without. Windows only.

```blood
pub fn Game.border(mut g: Game, on: bool) needs { Os, std.Unsafe }
```

Stays before all other windows. Windows only.

```blood
pub fn Game.on_top(mut g: Game, on: bool) needs { Os }
```

The picture of the window in its corner and in the task bar. A square of 256 by 256 dots suits all sizes. Windows only.

```blood
pub fn Game.window_icon(mut g: Game, image: Image) needs { Os }
```

The shape of the mouse pointer. For one of the game's own: `g.hold_mouse(.Hidden)`, and draw it last at `g.touch`. Windows only.

```blood
pub fn Game.pointer(mut g: Game, shape: Pointer) needs { Os }
```

Shakes a pad, 1 is as strongly as it can, for so many seconds. `fine`: the small quick motor in place of the heavy one. Windows only.

```blood
pub fn Game.shake_pad(mut g: Game, pad: u64, power: f32, secs: f32, fine: bool = false)
```

In [`games/window_game.blood`](../../games/window_game.blood).
