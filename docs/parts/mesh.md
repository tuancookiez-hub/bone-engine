# mesh

Shapes in 3D, made of triangles. Seen from outside, the corners of each go round to the left.

    let crate = games.Mesh.box(1.0, 1.0, 1.0)
    let ball = games.Mesh.ball(0.5)
    let tree = games.Mesh.cone(0.6, 1.8)
    let hills = games.Mesh.heights(100.0, 100.0, 65u32, heights)       // 65 numbers for each row, from far to near
    let road = games.Mesh.floor(4.0, 40.0).tiled(1.0, 10.0)            // its picture ten times along


One corner. The card reads these 36 bytes as they are.

```blood
pub struct Corner {
    pub x: f32
    pub y: f32
    pub z: f32
    /// Where the surface looks here.
    pub nx: f32
    pub ny: f32
    pub nz: f32
    /// The place on its picture, from 0 to 1.
    pub u: f32
    pub v: f32
    /// Its own colour, multiplied with that of the thing.
    pub tint: u32 = WHITE
}
```

```blood
pub struct Mesh { pub corners: Vec<Corner> = [], pub order: Vec<u32> = [] }
```

A flat piece with four corners around `middle`. It looks to where `right` and `up` would turn a screw.

```blood
pub fn Mesh.piece(mut m: Mesh, middle: V3, right: V3, up: V3)
```

```blood
pub fn Mesh.box(w: f32, h: f32, d: f32) -> Mesh
```

A floor that looks up.

```blood
pub fn Mesh.floor(w: f32, d: f32) -> Mesh
```

```blood
pub fn Mesh.ball(radius: f32, rings: u32 = 16) -> Mesh
```

Its picture that many times across and down, for a sheet from `Game.surface`.

```blood
pub fn Mesh.tiled(m: Mesh, across: f32, down: f32) -> Mesh
```

Stands upright, its middle at the middle.

```blood
pub fn Mesh.cylinder(radius: f32, high: f32, round: u32 = 32) -> Mesh
```

Its tip looks up, its middle is at half its height.

```blood
pub fn Mesh.cone(radius: f32, high: f32, round: u32 = 32) -> Mesh
```

A cylinder with half a ball at each end. `high` is the whole of it, both balls included.

```blood
pub fn Mesh.capsule(radius: f32, high: f32, rings: u32 = 8) -> Mesh
```

A ring that lies flat. `radius` goes to the middle of its band, `thick` is the radius of the band.

```blood
pub fn Mesh.torus(radius: f32, thick: f32, round: u32 = 48, band: u32 = 16) -> Mesh
```

Ground with hills, `w` by `d` metres. `heights` has `across` numbers for each row, the first row farthest away.

```blood
pub fn Mesh.heights(w: f32, d: f32, across: u32, heights: [f32]) -> Mesh
```

The heights in a picture, for `Mesh.heights(w, d, image.w, ...)`: black is 0, white is `high`.

```blood
pub fn Image.heights(i: Image, high: f32) -> Vec<f32>
```

How much it holds. Less than 0 means inside out, and a hole gives a wrong number: good for tests.

```blood
pub fn Mesh.volume(m: Mesh) -> f32
```

In [`games/mesh.blood`](../../games/mesh.blood).
