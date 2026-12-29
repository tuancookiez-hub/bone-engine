# hull_shape

The forms a body in 3D can have, and convex shapes made from points.

    let rock = hulls.points([games.v3(0.0, 1.0, 0.0), games.v3(1.0, 0.0, 0.0), ...])       // the tightest skin around them
    hulls.list.put(stone, games.Hull.of(rock, games.v3(0.0, 9.0, 0.0), 30.0))
    let barrel = hulls.points(games.drum_points(0.4, 1.2))
    let car = hulls.points(games.mesh_points(mesh))                                        // around a model

Points inside the skin and points in one plane do no harm. Fewer than 40 or so on the skin keep it quick. A shape is made once and used by any number of bodies.


```blood
pub enum HullForm {
    /// `size` is the whole width, height and depth.
    Box,
    /// `size.x` is the width.
    Ball,
    /// Upright, with round ends: `size.x` is the width, `size.y` the whole height.
    Pill,
    /// A convex shape from `Hulls.points`; its number is in `shape`.
    Points,
    /// Ground from `Hulls.ground`; its number is in `shape`. Never moves.
    Ground,
    /// Several of the others in one piece, from `Hulls.group`; its number is in `shape`.
    Group,
}
```

The corners of a mesh, for `Hulls.points`.

```blood
pub fn mesh_points(m: Mesh) -> Vec<V3>
```

The corners of an upright drum: a barrel, a coin, a wheel.

```blood
pub fn drum_points(radius: f32, tall: f32, corners: u32 = 16) -> Vec<V3>
```

Makes a convex shape around points, and gives back its number for `Hull.of`.

```blood
pub fn Hulls.points(mut w: Hulls, corners: [V3]) -> u32
```

A convex shape as something to look at, with flat sides, exactly as it is felt.

```blood
pub fn Hulls.skin(w: Hulls, shape: u32) -> Mesh
```

Puts several bodies together to one: a table, a hammer, a ship. Each has its place and turn in the whole, and its own weight, which says where the middle of the weight lies.  let table = hulls.group([games.Hull.box(games.v3(0.0, 0.75, 0.0), games.v3(1.2, 0.06, 0.8), 12.0), games.Hull.box(games.v3(-0.5, 0.36, 0.0), games.v3(0.08, 0.72, 0.6), 4.0), ...]) hulls.list.put(e, games.Hull.of(table, games.v3(0.0, 0.0, 0.0), 20.0))                // drawn at `hulls.seen`: 0, 0, 0 of the pieces lies there for part in hulls.pieces(table) { ... }                                               // what it is made of, for drawing  Pieces may be boxes, balls, pills and convex shapes. They may overlap. A group in a group is not possible, take its pieces.

```blood
pub fn Hulls.group(mut w: Hulls, pieces: [Hull]) -> u32
```

The pieces of a group, at their places in it.

```blood
pub fn Hulls.pieces(w: Hulls, shape: u32) -> Vec<Hull>
```

In [`games/hull_shape.blood`](../../games/hull_shape.blood).
