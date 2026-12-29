# body_free

Shapes with up to eight corners, and pills, for the 2D physics and for questions of a game's own.

    bodies.list.put(rock, games.Body.free(300.0, 100.0, [(-30.0f32, 20.0f32), (-10.0f32, -25.0f32), (25.0f32, -15.0f32), (35.0f32, 20.0f32)]).loose())
    bodies.list.put(hero, games.Body.pill(100.0, 100.0, 30.0, 60.0))                 // slides over edges on which a box would stick
    let slope = games.Shape.free(0.0, 0.0, [(0.0f32, 0.0f32), (100.0f32, 0.0f32), (0.0f32, -50.0f32)])

Corners are told from `x`, `y`, in any order. What lies inside of the others is left out, as shapes have no dents: put several bodies together for that, or use joints. The body's place becomes the
middle of its weight, so read `x` and `y` again afterwards. `body.corners_now()` has the corners on the page, to draw them.


The corners as they are seen from the middle, not turned. `count` 0: a box or a circle.

```blood
pub struct Corners { pub at: [[f32; 2]; 8] = [[0.0f32; 2]; 8], pub count: u32 = 0, pub soft: f32 = 0.0 }
```

```blood
pub fn Shape.free(x: f32, y: f32, corners: [(f32, f32)], turn: f32 = 0.0) -> Shape
```

Round at both ends of its longer side.

```blood
pub fn Shape.pill(x: f32, y: f32, w: f32, h: f32, turn: f32 = 0.0) -> Shape
```

```blood
pub fn Body.free(x: f32, y: f32, corners: [(f32, f32)], weight: f32 = 1.0) -> Body
```

```blood
pub fn Body.pill(x: f32, y: f32, w: f32, h: f32, weight: f32 = 1.0) -> Body
```

Where the corners are on the page now. A pill gives the middles of its two round ends.

```blood
pub fn Body.corners_now(b: Body) -> Vec<(f32, f32)>
```

Draws a body as what it is, in one colour.

```blood
pub fn Game.body(mut g: Game, b: Body, tint: u32)
```

In [`games/body_free.blood`](../../games/body_free.blood).
