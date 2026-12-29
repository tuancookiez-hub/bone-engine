# curve

Soft curves through places, in 2D and 3D: rails, flights of a camera, the way of a foe, a rope to draw.

    let rail = games.Curve3.through([games.v3(0.0, 1.0, 0.0), games.v3(4.0, 2.0, 1.0), games.v3(8.0, 1.0, 0.0)])
    far += 3.0f32 * g.step                                    // three metres a second, however the places lie
    cart.place = rail.at(far)
    cart.spin = games.Spin.between(games.v3(0.0, 0.0, -1.0), rail.way(far))

On a page `z` is 0: `games.v3(x, y, 0.0)`. `g.curve(rail, 4.0, tint)` draws it there, `g.curve3(rail)` in the world.


```blood
pub struct Curve3 {
    /// The places it goes through.
    pub points: Vec<V3>
    /// The end goes over into the start.
    pub closed: bool = false
}
```

```blood
pub fn Curve3.through(points: [V3], closed: bool = false) -> Curve3
```

After `points` were changed.

```blood
pub fn Curve3.settle(mut c: Curve3)
```

How long it is.

```blood
pub fn Curve3.long(c: Curve3) -> f32
```

The place so far from the start. Beyond the ends it stays there, or goes round when it is closed.

```blood
pub fn Curve3.at(c: Curve3, far: f32) -> V3
```

Which way it goes there, of length 1.

```blood
pub fn Curve3.way(c: Curve3, far: f32) -> V3
```

How far along it is nearest to a place.

```blood
pub fn Curve3.near(c: Curve3, place: V3) -> f32
```

Draws it on the page, or in the world of a 2D camera.

```blood
pub fn Game.curve(mut g: Game, c: Curve3, thick: f32, tint: u32)
```

Draws it in 3D, to see where it goes.

```blood
pub fn Game.curve3(mut g: Game, c: Curve3, tint: u32 = LINE_TINT, width: f32 = 2.0)
```

In [`games/curve.blood`](../../games/curve.blood).
