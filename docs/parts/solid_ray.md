# solid_ray

From a place on the page to a ray into the world, and back. For clicking on things, and for names over heads.

    let ray = g.ray(g.touch.x, g.touch.y)
    if ray.floor(0.0) is .Some(p) { walk_to(p) }                    // where it meets the floor
    if ray.ball(foe.place, 0.5) is .Some(far) { hit(ray.at(far)) }
    if g.on_page(head) is .Some(p) { g.write(name, p.x, p.y) }      // None behind the camera

Without a `Game`: `eye.ray(x, y, shape)` and `eye.spot(place, shape)`, with x and y from -1 to 1 across the window, y down, and `shape` its width by its height.


It begins at `from` and goes on along `way`, which is one metre long.

```blood
pub struct Ray3 { pub from: V3, pub way: V3 }
```

A place on the page. `far` is how many metres it is in front of the camera.

```blood
pub struct Spot3 { pub x: f32, pub y: f32, pub far: f32 }
```

```blood
pub fn Eye.ray(e: Eye, x: f32, y: f32, shape: f32) -> Ray3
```

None when it is behind the camera. What is beside the window comes back with numbers beyond -1 and 1.

```blood
pub fn Eye.spot(e: Eye, place: V3, shape: f32) -> Option<Spot3>
```

Width by height of the 3D picture, for `Eye.matrix`.

```blood
pub fn Game.shape(g: Game) -> f32
```

The ray under a place on the page.

```blood
pub fn Game.ray(g: Game, x: f32, y: f32) -> Ray3
```

Where on the page a place in the world is seen.

```blood
pub fn Game.on_page(g: Game, place: V3) -> Option<Spot3>
```

```blood
pub fn Ray3.at(r: Ray3, far: f32) -> V3
```

Where it meets the flat plane through `on` that looks along `up`.

```blood
pub fn Ray3.plane(r: Ray3, on: V3, up: V3) -> Option<f32>
```

Where it meets a flat floor at this height.

```blood
pub fn Ray3.floor(r: Ray3, height: f32) -> Option<V3>
```

How far it is to a ball. 0 when it begins inside.

```blood
pub fn Ray3.ball(r: Ray3, middle: V3, radius: f32) -> Option<f32>
```

How far it is to a box of this size that is turned by `spin`. 0 when it begins inside.

```blood
pub fn Ray3.box(r: Ray3, middle: V3, size: V3, spin: Spin = Spin
```

In [`games/solid_ray.blood`](../../games/solid_ray.blood).
