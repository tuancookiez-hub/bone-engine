# show_shapes

Shows what the physics feels, over what the game looks like: green moves, grey stands still, blue sleeps, yellow only tells who is inside.

    if g.held(games.KEY_F1) { g.show_bodies(bodies); g.show_hulls(hulls) }


Bodies in 2D and what they touch.

```blood
pub fn Game.show_bodies(mut g: Game, w: Bodies)
```

Bodies in 3D. Of ground from a mesh, only what lies within `near` metres of the camera.

```blood
pub fn Game.show_hulls(mut g: Game, w: Hulls, near: f32 = 25.0) needs { Card, std.Unsafe }
```

In [`games/show_shapes.blood`](../../games/show_shapes.blood).
