# thumbs

A stick and buttons on the screen, for thumbs. They are the first game pad: `g.steer()` and everything written for `g.pads[0]` works with them, so a game
needs one line for phones, before its loop.

    g.thumbs = games.Thumbs { buttons: [games.PAD_A, games.PAD_B] }

The stick has no place of its own: it is where the left thumb goes down, anywhere in the left part of the screen. With `look` there is one for the right
thumb too. Both keep clear of the camera's hole and round corners. A finger that plays them is `taken` in `g.fingers`, and `g.touch` never hears of it.
On the PC they show only with `on_pc: true`, and the mouse plays them.


```blood
pub struct Thumbs {
    pub stick: bool = true
    /// A second stick for `pad.look_x` and `pad.look_y`, right of the middle.
    pub look: bool = false
    /// Up to four, at the lower right: the first where the thumb rests, the others around it.
    pub buttons: Vec<u32> = []
    /// How large they are, and how much of what is behind them they hide.
    pub size: f32 = 1.0
    pub solid: f32 = 0.35
    pub on_pc: bool = false
    /// False hides them, for a menu.
    pub on: bool = true
}
```

In [`games/thumbs.blood`](../../games/thumbs.blood).
