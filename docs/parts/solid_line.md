# solid_line

Lines and boxes in 3D, to see what the rules see: ways, touches, reaches. They have the same width near and far, and no light falls on them.

    g.line3(from, to, games.tint(1.0, 0.8, 0.2))
    g.box3(crate.place, games.v3(1.0, 1.0, 1.0), crate.spin)
    g.ring3(lamp.place, games.v3(0.0, 1.0, 0.0), lamp.reach)

What stands behind other things is still there, but faint.


`width` in dots of the screen.

```blood
pub fn Game.line3(mut g: Game, from: V3, to: V3, tint: u32 = LINE_TINT, width: f32 = 2.0)
```

The twelve edges of a box around `middle`.

```blood
pub fn Game.box3(mut g: Game, middle: V3, size: V3, spin: Spin = Spin
```

A circle that looks along `up`.

```blood
pub fn Game.ring3(mut g: Game, middle: V3, up: V3, radius: f32, tint: u32 = LINE_TINT, width: f32 = 2.0)
```

In [`games/solid_line.blood`](../../games/solid_line.blood).
