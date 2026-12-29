# camera

What is seen of the world: a camera with a place, zoom and turn, that follows softly and can shake.

    let cam = games.Camera.new(1280.0, 720.0)
    while g.next() {
        cam.follow(hero.x, hero.y, g.step)
        g.look(cam)
        ...                   // places in the world
        g.look_page()
        ...                   // places on the page again: points, buttons
        g.show()
    }

The card does the reckoning, so a camera costs nothing for each picture.


From left to right and top to bottom. A turned view has the one that goes around it.

```blood
pub struct Sight { pub left: f32 = 0.0, pub top: f32 = 0.0, pub right: f32 = 0.0, pub bottom: f32 = 0.0 }
```

Whether anything within `reach` of a place can be seen.

```blood
pub fn Sight.near(s: Sight, x: f32, y: f32, reach: f32) -> bool
```

From places in the world to places on the page: x goes `ax` to the right and `ay` down, y goes `bx` and `by`, and all of it moves by `x`, `y`.

```blood
pub struct View { pub ax: f32 = 1.0, pub ay: f32 = 0.0, pub bx: f32 = 0.0, pub by: f32 = 1.0, pub x: f32 = 0.0, pub y: f32 = 0.0, 0.0, 0.0, 0.0]}
```

```blood
pub fn View.place(v: View, x: f32, y: f32) -> (f32, f32)
```

The other way round.

```blood
pub fn View.back(v: View, x: f32, y: f32) -> (f32, f32)
```

What a view shows of the world when `s` is seen of the page.

```blood
pub fn View.seen(v: View, s: Sight) -> Sight
```

```blood
pub struct Camera {
    /// What of the world is in the middle.
    pub x: f32 = 0.0
    pub y: f32 = 0.0
    /// 2 shows everything twice as large. More than 0.
    pub zoom: f32 = 1.0
    /// The camera turned to the right, in radians: the world turns to the left.
    pub turn: f32 = 0.0
    /// The page, as given to `Game.open`.
    pub wide: f32
    pub high: f32
}
```

```blood
pub fn Camera.new(wide: f32, high: f32) -> Camera
```

Goes towards a place, equally quickly at any number of pictures a second. `quick`: 6 is calm, 20 is close behind.

```blood
pub fn Camera.follow(mut c: Camera, x: f32, y: f32, step: f32, quick: f32 = 6.0)
```

Stays inside a part of the world. When that is smaller than the view, its middle is shown. Does not regard a turned view.

```blood
pub fn Camera.keep_inside(mut c: Camera, left: f32, top: f32, right: f32, bottom: f32)
```

Shakes by up to that many units of the page, less and less. A weaker shake does not end a stronger one. Needs `live`.

```blood
pub fn Camera.shake(mut c: Camera, strength: f32)
```

Lets a shake fade, once for each picture.

```blood
pub fn Camera.live(mut c: Camera, step: f32)
```

How the world lies on the page.

```blood
pub fn Camera.view(c: Camera) -> View
```

```blood
pub fn Camera.to_page(c: Camera, x: f32, y: f32) -> (f32, f32)
```

Where in the world a place on the page is, such as `g.touch`.

```blood
pub fn Camera.to_world(c: Camera, x: f32, y: f32) -> (f32, f32)
```

In [`games/camera.blood`](../../games/camera.blood).
