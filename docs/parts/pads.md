# pads

Game pads, up to four: on Windows through XInput, which is looked for when the game starts; without it there are simply no pads. On Android the first one.

    let pad = g.pads[0]
    if pad.there { hero.x += pad.x * 200.0f32 * g.step }
    if pad.pressed(games.PAD_A) { hero.jump() }


```blood
pub const PAD_UP: u32
```

```blood
pub const PAD_DOWN: u32
```

```blood
pub const PAD_LEFT: u32
```

```blood
pub const PAD_RIGHT: u32
```

```blood
pub const PAD_START: u32
```

```blood
pub const PAD_BACK: u32
```

The sticks pushed in, and the buttons at the shoulders.

```blood
pub const PAD_STICK_LEFT: u32
```

```blood
pub const PAD_STICK_RIGHT: u32
```

```blood
pub const PAD_SHOULDER_LEFT: u32
```

```blood
pub const PAD_SHOULDER_RIGHT: u32
```

```blood
pub const PAD_A: u32
```

```blood
pub const PAD_B: u32
```

```blood
pub const PAD_X: u32
```

```blood
pub const PAD_Y: u32
```

Sticks go from -1 to 1, right and down are more than 0; triggers from 0 to 1. A stick at rest gives exactly 0.

```blood
pub struct Pad {
    pub there: bool = false
    pub x: f32 = 0.0
    pub y: f32 = 0.0
    pub look_x: f32 = 0.0
    pub look_y: f32 = 0.0
    pub trigger_left: f32 = 0.0
    pub trigger_right: f32 = 0.0
}
```

```blood
pub fn Pad.held(p: Pad, button: u32) -> bool
```

```blood
pub fn Pad.pressed(p: Pad, button: u32) -> bool
```

```blood
pub fn Pad.released(p: Pad, button: u32) -> bool
```

In [`games/pads.blood`](../../games/pads.blood).
