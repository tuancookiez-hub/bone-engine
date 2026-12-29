# path_ground

Ground to walk on in 3D, worked out from shapes: where somebody of a certain width and height can stand, over slopes and steps, under bridges and up the stairs.

    let ground = games.PathGround.new()                                  // or new(games.PathMaking { wide: 0.6, climb: 0.2, cell: 0.25 })
    ground.add(mesh, games.v3(0.0, 0.0, 0.0))                            // any shape at its place: `spin` and `size` may follow
    ground.add_hulls(hulls)                                              // everything in the physics that stands still
    ground.make()

    let way = ground.find(from, to)
    while g.next() { place = place.plus(way.step(place).times(1.4f32 * g.step)) }

A door or a cart that moves: tell where it is, whenever you like; only a real change costs something.

    ground.block(door, place, size, spin)
    ground.unblock(door)

`path_find.blood` has the search, `path_crowd.blood` lets hundreds go at the same time. One ground is for one width: for a giant make another.


```blood
pub struct PathMaking {
    /// The ground is looked at in squares of this size, in metres. Smaller ones see narrower gaps, and take more memory and time.
    pub cell: f32 = 0.2
    /// Half the width of who walks, and how tall that is.
    pub wide: f32 = 0.35
    pub tall: f32 = 1.8
    /// The highest step, and the steepest slope in radians, as with `Walker`.
    pub climb: f32 = 0.4
    pub steep: f32 = 0.9
    /// Islands smaller than so many square metres are left out: the tops of walls and posts.
    pub least: f32 = 1.0
}
```

```blood
pub struct PathGround {
    /// Ways that nobody can walk: `games/path_jump.blood`.
    pub jumps: Vec<PathJump> = []
    pub how: PathMaking = PathMaking {}
    /// Goes up whenever something was blocked or freed.
    pub changed: u32 = 0
}
```

```blood
pub fn PathGround.new(how: PathMaking = PathMaking
```

Adds a shape: hills, a house, stairs.

```blood
pub fn PathGround.add(mut p: PathGround, mesh: Mesh, place: V3 = V3
```

Adds a shape that is filled, as a rock is, so that nobody stands inside of it.

```blood
pub fn PathGround.add_solid(mut p: PathGround, mesh: Mesh, place: V3 = V3
```

Adds every body that never moves, and is not hollow. `layers`: only those with one of these bits in their `layer`, so that doors and lifts can be left out.

```blood
pub fn PathGround.add_hulls(mut p: PathGround, w: Hulls, layers: u32 = 0xffffffff)
```

Works the ground out from all that was added. Again after more was added.

```blood
pub fn PathGround.make(mut p: PathGround)
```

Says where a thing that moves is now. Whoever comes across looks for another way.

```blood
pub fn PathGround.block(mut p: PathGround, who: Entity, place: V3, size: V3, spin: Spin = Spin
```

```blood
pub fn PathGround.unblock(mut p: PathGround, who: Entity)
```

In [`games/path_ground.blood`](../../games/path_ground.blood).
