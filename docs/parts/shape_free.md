# shape_free

Free shapes in 2D: triangles, polygons with any corners, pieces of a cake, arcs, and lines through many places.

    g.polygon([(100.0, 100.0), (220.0, 140.0), (160.0, 260.0)], games.tint(0.9, 0.3, 0.3))
    g.pie(400.0, 300.0, 60.0, 0.0, 1.5, games.WHITE)          // from the right, turning to the right, in radians
    g.arc(400.0, 300.0, 80.0, 0.0, 4.0, 8.0, games.WHITE)     // 8 wide: a ring that fills up
    g.path([(0.0, 0.0), (50.0, 80.0), (120.0, 40.0)], 4.0, games.WHITE)

Edges are soft for solid tints. See-through ones have hard edges, as a soft rim would show twice.


```blood
pub fn Game.triangle(mut g: Game, a: (f32, f32), b: (f32, f32), c: (f32, f32), tint: u32)
```

Filled, with corners in order around it. It may have bays, but its edges must not cross.

```blood
pub fn Game.polygon(mut g: Game, corners: [(f32, f32)], tint: u32)
```

A piece of a cake: from one direction to another, by the hands of the clock.

```blood
pub fn Game.pie(mut g: Game, x: f32, y: f32, r: f32, from: f32, to: f32, tint: u32)
```

A part of a ring, `thick` wide, with round ends.

```blood
pub fn Game.arc(mut g: Game, x: f32, y: f32, r: f32, from: f32, to: f32, thick: f32, tint: u32)
```

A line through many places.

```blood
pub fn Game.path(mut g: Game, points: [(f32, f32)], thick: f32, tint: u32)
```

In [`games/shape_free.blood`](../../games/shape_free.blood).
