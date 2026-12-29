# fingers

Several fingers at once. On the PC the pressed mouse is the only one, so the same code can be tried there.

    for f in g.fingers {
        if f.began { spark(f.x, f.y) }
        if f.down { pull(f.x - f.from_x, f.y - f.from_y) }
    }

`g.touch` is the first of them, for games that need only one.


```blood
pub struct Finger {
    /// The same number for as long as this finger stays on the screen.
    pub id: u32
    /// Where it is on the page, and where it went down.
    pub x: f32
    pub y: f32
    pub from_x: f32
    pub from_y: f32
    pub down: bool = true
    /// Went down, or was lifted, since the last picture. A quick tap is both at once.
    pub began: bool = true
    pub ended: bool = false
    /// It plays the stick or a button of `g.thumbs`.
    pub taken: bool = false
}
```

```blood
pub fn Game.finger(g: Game, id: u32) -> Option<Finger>
```

In [`games/fingers.blood`](../../games/fingers.blood).
