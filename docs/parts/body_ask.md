# body_ask

Questions to the bodies: what does a ray hit first, who is inside a shape.

    if bodies.ray(x, y, 900.0, 0.0) is .Some(hit) { hurt(hit.who); spark(hit.x, hit.y) }
    near.clear()
    bodies.inside(games.Shape.circle(x, y, 120.0), mut near)            // everybody near the explosion

They look where the bodies were sorted at the last `step`. Bodies that were added or carried far away since then are found after the next one.


```blood
pub struct Seen { pub who: Entity, pub part: f32, pub x: f32, pub y: f32, pub dx: f32, pub dy: f32 }
```

The first body on the way, among those whose `layer` has a bit of `meets`. `skip`: who shoots does not hit himself. Hollow ones stop no ray.

```blood
pub fn Bodies.ray(w: Bodies, x: f32, y: f32, dx: f32, dy: f32, meets: u32 = 0xffffffff, skip: Entity = Entity
```

Everybody who touches a shape, added to `out`.

```blood
pub fn Bodies.inside(w: Bodies, s: Shape, mut out: Vec<Entity>, meets: u32 = 0xffffffff)
```

In [`games/body_ask.blood`](../../games/body_ask.blood).
