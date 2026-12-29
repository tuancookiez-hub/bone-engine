# body_shape

Circles, boxes and turned boxes: whether they touch, how deep and in which direction, and where a ray hits them.

    let ball = games.Shape.circle(100.0, 100.0, 20.0)
    let crate = games.Shape.box(130.0, 100.0, 40.0, 40.0, 0.3)
    if games.meet(ball, crate) is .Some(m) { x -= m.dx * m.deep; y -= m.dy * m.deep }      // the ball moves out
    if games.ray(0.0, 0.0, 500.0, 0.0, crate) is .Some(r) { spark(r.x, r.y) }


```blood
pub struct Shape {
    /// Its middle.
    pub x: f32
    pub y: f32
    /// Half its width and height. For a circle both are its radius.
    pub hw: f32
    pub hh: f32
    /// How far it is turned to the right.
    pub sin: f32 = 0.0
    pub cos: f32 = 1.0
    pub round: bool = false
    /// Other corners than those of a box: `games/body_free.blood`.
    pub free: Corners = Corners {}
}
```

```blood
pub fn Shape.circle(x: f32, y: f32, r: f32) -> Shape
```

By its middle, whole width and whole height, turned to the right in radians.

```blood
pub fn Shape.box(x: f32, y: f32, w: f32, h: f32, turn: f32 = 0.0) -> Shape
```

Half the width and height of the upright box around it.

```blood
pub fn Shape.around(s: Shape) -> (f32, f32)
```

Whether a place lies inside.

```blood
pub fn Shape.holds(s: Shape, x: f32, y: f32) -> bool
```

How two shapes lie to each other: the direction from the first to the second, and how far apart they are that way. Below 0 they overlap by so much. Between two boxes that do not touch, `far` can be less than the true distance, but is never below 0.

```blood
pub struct Gap { pub dx: f32, pub dy: f32, pub far: f32 }
```

```blood
pub fn gap(a: Shape, b: Shape) -> Gap
```

Two shapes that touch: the direction from the first to the second (of length 1), how deep they overlap, and about where.

```blood
pub struct Meet { pub dx: f32, pub dy: f32, pub deep: f32, pub x: f32, pub y: f32 }
```

```blood
pub fn meet(a: Shape, b: Shape) -> Option<Meet>
```

Where a ray hits: how much of its way is done, from 0 to 1, the place, and the direction the surface faces.

```blood
pub struct Struck { pub part: f32, pub x: f32, pub y: f32, pub dx: f32, pub dy: f32 }
```

A ray from a place, as long as `(dx, dy)`. One that starts inside hits at once, and the surface faces back along the ray.

```blood
pub fn ray(x: f32, y: f32, dx: f32, dy: f32, s: Shape) -> Option<Struck>
```

When the second shape moves by `(dx, dy)`: which part of the way it gets until it touches the first (in `far`), and the direction from the first to the second there.

```blood
pub fn sweep(a: Shape, b: Shape, dx: f32, dy: f32) -> Option<Gap>
```

In [`games/body_shape.blood`](../../games/body_shape.blood).
