# hull_ground

Ground that never moves: any mesh, or hills from a row of heights.

    let land = games.hills(heights.view_of(), 65, 2.0)              // 65 heights in each row, 2 metres apart
    let model = g.model(land)                                       // what is seen
    let shape = hulls.ground(land)                                  // is also what is stood on
    hulls.list.put(ground, games.Hull.of(shape, games.v3(0.0, 0.0, 0.0), 0.0))

It is solid from the side its triangles look to. Between two triangles that lie flat to each other nothing bumps, so a floor of many pieces is as smooth as one.


A mesh of hills. `heights` go row by row, from the back to the front (`z` grows), `wide` in each row and `step` metres apart. Its middle is at 0, 0.

```blood
pub fn hills(heights: [f32], wide: u64, step: f32) -> Mesh
```

Makes ground of a mesh, and gives back its number for `Hull.of`.

```blood
pub fn Hulls.ground(mut w: Hulls, mesh: Mesh) -> u32
```

In [`games/hull_ground.blood`](../../games/hull_ground.blood).
