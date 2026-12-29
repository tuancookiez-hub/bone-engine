# sprite_show

One picture of the window, from everything that is to be drawn to the screen.


Draws all pictures, one go for each run, and shows them. They are placed on a page of `wide` by `high`, fitted into the window. With `keep` the finished image also comes back as dots, for checking. None when there was nothing to draw on.

```blood
pub fn Painter.show(mut p: Painter, pictures: [Picture], runs: [Run], views: [View], mut space: Space, wide: f32, high: f32, back: (f32, f32, f32), keep: bool) -> Option<Shot> needs { Card, std.Unsafe, std.tasks.Tasks }
```

In [`games/sprite_show.blood`](../../games/sprite_show.blood).
