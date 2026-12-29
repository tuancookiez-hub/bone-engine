# space

Places, turns and the camera in 3D. Lengths are metres, x goes right, y goes up, and z comes towards you, as in Bevy.

    let eye = games.Eye.at(games.v3(-2.5, 4.5, 9.0), games.v3(0.0, 0.0, 0.0))
    let lean = games.Spin.around(games.v3(0.0, 1.0, 0.0), 0.5)
    let ahead = lean.turn(games.v3(0.0, 0.0, -1.0))


```blood
pub struct V3 { pub x: f32 = 0.0, pub y: f32 = 0.0, pub z: f32 = 0.0 }
```

```blood
pub fn v3(x: f32, y: f32, z: f32) -> V3
```

```blood
pub fn V3.plus(a: V3, b: V3) -> V3
```

```blood
pub fn V3.minus(a: V3, b: V3) -> V3
```

```blood
pub fn V3.times(a: V3, k: f32) -> V3
```

```blood
pub fn V3.dot(a: V3, b: V3) -> f32
```

Stands upright on both.

```blood
pub fn V3.cross(a: V3, b: V3) -> V3
```

```blood
pub fn V3.long(a: V3) -> f32
```

The same direction, one metre long. What has no length stays as it is.

```blood
pub fn V3.unit(a: V3) -> V3
```

How something is turned (a quaternion). It never locks up, whatever the order of turns.

```blood
pub struct Spin { pub x: f32 = 0.0, pub y: f32 = 0.0, pub z: f32 = 0.0, pub w: f32 = 1.0 }
```

Turned by `angle` radians around a direction, to the left when it points at you.

```blood
pub fn Spin.around(axis: V3, angle: f32) -> Spin
```

First `a`, then `b`.

```blood
pub fn Spin.then(a: Spin, b: Spin) -> Spin
```

```blood
pub fn Spin.turn(q: Spin, p: V3) -> V3
```

The camera.

```blood
pub struct Eye {
    pub place: V3
    pub to: V3
    /// How much is seen from top to bottom, in radians.
    pub wide: f32 = 0.7853982
    /// Nothing nearer than this is seen. There is no farthest.
    pub near: f32 = 0.1
    /// Moves the middle of the picture to the right and down, 1 for half the window: for a view beside panels.
    pub aside: f32 = 0.0
    pub below: f32 = 0.0
    /// Metres that the camera stands farther back than it says, from `Eye.flat`. Haze, shadows and sounds do not count them.
    pub behind: f32 = 0.0
}
```

```blood
pub fn Eye.at(place: V3, to: V3) -> Eye
```

A camera without perspective, for strategy, building and board games: far things are as large as near ones. `tall` is how many metres are seen from top to bottom.  g.space.eye = games.Eye.flat(games.v3(20.0, 20.0, 20.0), games.v3(0.0, 0.0, 0.0), 18.0)  It looks through a very long lens from far away, so that everything else in the engine works as with any other camera. The sky is one colour then, as only a tiny part of it is seen.

```blood
pub fn Eye.flat(place: V3, to: V3, tall: f32) -> Eye
```

Right, up and back as the camera has them.

```blood
pub fn Eye.ways(e: Eye) -> (V3, V3, V3)
```

From the world to the screen, column by column. Near is 1 and far is 0: that way far things do not flicker through each other.

```blood
pub fn Eye.matrix(e: Eye, shape: f32) -> [f32; 16]
```

What the sun sees around `middle`, for its shadows: `reach` metres to each side. It moves in whole dots of the shadow image, or edges would crawl.

```blood
pub fn sun_matrix(sun: V3, middle: V3, reach: f32, dots: f32) -> [f32; 16]
```

A place through a matrix, before it is divided by the last number.

```blood
pub fn through(m: [f32; 16], p: V3) -> (f32, f32, f32, f32)
```

In [`games/space.blood`](../../games/space.blood).
