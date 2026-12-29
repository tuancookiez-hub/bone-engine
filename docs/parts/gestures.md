# gestures

What fingers mean: tap, double tap, long press, wipe, and two fingers that pull, turn or enlarge.

    let hands = games.Gestures.new()
    while g.next() {
        hands.next(g)
        if hands.tap is .Some(at) { select(at.0, at.1) }
        if hands.held is .Some(at) { open_menu(at.0, at.1) }           // stays in one place for half a second
        if hands.wipe is .Some(way) { if way.0 > 0.5f32 { next_page() } }  // a quick stroke: its direction, of length 1
        camera.x -= hands.pull_x / camera.zoom                          // one finger or two
        camera.zoom *= hands.zoom                                       // 1 while nobody spreads two fingers
        turn += hands.turn                                              // in radians
    }

Fingers on the stick and buttons of `g.thumbs` do not count. On the PC the mouse is the only finger, and its wheel gives `zoom`.


```blood
pub struct Gestures {
    pub tap: Option<(f32, f32)> = .None
    /// The second of two quick taps in one place. It was told as a `tap` too.
    pub twice: Option<(f32, f32)> = .None
    pub held: Option<(f32, f32)> = .None
    pub wipe: Option<(f32, f32)> = .None
    /// How far it went since the last picture, and where the middle of the fingers is.
    pub pull_x: f32 = 0.0
    pub pull_y: f32 = 0.0
    pub zoom: f32 = 1.0
    pub turn: f32 = 0.0
    pub x: f32 = 0.0
    pub y: f32 = 0.0
    /// How many fingers are down.
    pub count: u64 = 0
    /// Dots that a finger may shake and still stay in its place, and seconds for a long press.
    pub shake: f32 = 18.0
    pub long: f32 = 0.5
}
```

```blood
pub fn Gestures.new() -> Gestures
```

```blood
pub fn Gestures.next(mut h: Gestures, g: Game)
```

In [`games/gestures.blood`](../../games/gestures.blood).
