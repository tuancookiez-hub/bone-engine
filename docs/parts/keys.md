# keys

Keys, mouse buttons and the wheel. A mouse button is a key like any other.

    if g.pressed(games.KEY_SPACE) { hero.jump() }          // only in the picture in which it went down
    if g.held(games.MOUSE_RIGHT) { hero.aim(g.touch.x, g.touch.y) }
    let (dx, dy) = g.steer()                               // WASD, arrows, or the first game pad
    cam.zoom *= 1.0f32 + g.wheel * 0.1f32

Letters and digits are their own sign: `0x45` is E, `0x31` is 1.


```blood
pub const MOUSE_LEFT: u32
```

```blood
pub const MOUSE_RIGHT: u32
```

```blood
pub const MOUSE_MIDDLE: u32
```

```blood
pub const MOUSE_BACK: u32
```

```blood
pub const MOUSE_FORWARD: u32
```

```blood
pub const KEY_BACKSPACE: u32
```

```blood
pub const KEY_TAB: u32
```

```blood
pub const KEY_ENTER: u32
```

```blood
pub const KEY_SHIFT: u32
```

```blood
pub const KEY_CONTROL: u32
```

```blood
pub const KEY_ALT: u32
```

```blood
pub const KEY_ESCAPE: u32
```

```blood
pub const KEY_SPACE: u32
```

```blood
pub const KEY_LEFT: u32
```

```blood
pub const KEY_UP: u32
```

```blood
pub const KEY_RIGHT: u32
```

```blood
pub const KEY_DOWN: u32
```

```blood
pub const KEY_DELETE: u32
```

```blood
pub const KEY_A: u32
```

```blood
pub const KEY_D: u32
```

```blood
pub const KEY_E: u32
```

```blood
pub const KEY_Q: u32
```

```blood
pub const KEY_R: u32
```

```blood
pub const KEY_S: u32
```

```blood
pub const KEY_W: u32
```

```blood
pub const KEY_F1: u32
```

What every key does. A key that goes down and up between two pictures was pressed and released, though never held.

```blood
pub struct Keys {
    /// What was typed since the last picture, in order: for `TextField` (games/text_field.blood).
    pub typed: Vec<Typed> = []
}
```

```blood
pub fn Keys.new() -> Keys
```

```blood
pub fn Keys.held(k: Keys, key: u32) -> bool
```

```blood
pub fn Keys.pressed(k: Keys, key: u32) -> bool
```

```blood
pub fn Keys.released(k: Keys, key: u32) -> bool
```

A key goes down or up. A key that is held repeats itself; that is no new press.

```blood
pub fn Keys.turn(mut k: Keys, key: u32, down: bool)
```

A new picture begins: what was pressed and released is over.

```blood
pub fn Keys.next(mut k: Keys)
```

Everything goes up, because another window has the keyboard now and nobody would tell.

```blood
pub fn Keys.let_go(mut k: Keys)
```

Whether a key or mouse button is held down now.

```blood
pub fn Game.held(g: Game, key: u32) -> bool
```

Whether it went down since the last picture.

```blood
pub fn Game.pressed(g: Game, key: u32) -> bool
```

Whether it went up since the last picture.

```blood
pub fn Game.released(g: Game, key: u32) -> bool
```

Where the player wants to go, by WASD, the arrows or the left stick and cross of the first game pad: right and down are more than 0, and together never more than 1 long.

```blood
pub fn Game.steer(g: Game) -> (f32, f32)
```

In [`games/keys.blood`](../../games/keys.blood).
