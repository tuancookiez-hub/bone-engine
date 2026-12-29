# path

A way around walls: the list of corners somebody goes to, one after the other. On tile maps it comes from `games/path_map.blood`, in 3D from `games/path_ground.blood`,
and a crowd that keeps apart is in `games/path_crowd.blood`.

    let way = map.find(x, y, goal_x, goal_y)          // 2D
    let (dx, dy) = way.steer(x, y)                    // where to go now: length 1, or 0, 0 when it is there

    let way = ground.find(from, to)                   // 3D
    let ahead = way.step(place)                       // the same as a V3 that lies flat


```blood
pub struct PathWay {
    /// Every corner, the last one is the goal. In 2D `z` is 0.
    pub points: Vec<V3> = []
    /// The corner it goes to now.
    pub next: u64 = 0
    /// False when the goal cannot be reached. The way then ends as near to it as one can get, and is empty when it begins there already.
    pub whole: bool = false
}
```

Nothing is left to go.

```blood
pub fn PathWay.over(w: PathWay) -> bool
```

Metres, or dots of the page, from here to the end.

```blood
pub fn PathWay.left(w: PathWay, place: V3) -> f32
```

The direction to go in now, of length 1 and lying flat. A corner counts as reached when it is nearer than `close`. All 0 once it is there.

```blood
pub fn PathWay.step(mut w: PathWay, place: V3, close: f32 = 0.2) -> V3
```

The same on a page. `close` is in the measure of the page.

```blood
pub fn PathWay.steer(mut w: PathWay, x: f32, y: f32, close: f32 = 4.0) -> (f32, f32)
```

In [`games/path.blood`](../../games/path.blood).
