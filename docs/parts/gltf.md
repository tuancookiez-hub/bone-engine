# gltf

Models from glTF 2.0 files, `.glb` or `.gltf`, as Blender writes them. A game says `g.load_model("fox.glb")`, see `gltf_show.blood`.
This side only calculates and asks no system for anything:

    let beside = [...]                                          // the bytes of each file named by `ModelFile.wants(file)?`
    let fox = games.ModelFile.read(file.view_of(), beside)?

Read are shapes, the tree they hang in, materials with their pictures (PNG or JPEG), bones and animations. Everything of one material
becomes one part, so the card draws it in one go. A broken file fails with the reason.

Corners may have colours of their own, and melt into other shapes (morph targets), as faces do. Not read: cameras, lamps, packed shapes (Draco, meshopt).


A whole model in memory.

```blood
pub struct ModelFile {
    pub parts: Vec<ModelPart> = []
    pub paints: Vec<ModelPaint> = []
    pub pictures: Vec<ModelPicture> = []
    /// The tree of the file, with its animations. Also models that stand still have one: things can be hung on it.
    pub bones: Bones = Bones {}
    /// The box around it, as it stands at rest.
    pub low: V3 = V3 {}
    pub high: V3 = V3 {}
    /// Whether bones or animations move its corners.
    pub moving: bool = false
}
```

All of a model that has the same material. `holds` has four numbers for each corner when bones move it: which four, and how strongly.

```blood
pub struct ModelPart { pub mesh: Mesh = Mesh {}, pub holds: Vec<u32> = [], pub paint: u64 = 0, pub melts: Vec<ModelMelt> = [] }
```

How far corners go to become another shape, whose number is that of its name in `Bones.melts`: three numbers for each, from corner `from` on. `ways` may be empty.

```blood
pub struct ModelMelt { pub n: u32, pub from: u64 = 0, pub places: Vec<f32> = [], pub ways: Vec<f32> = [] }
```

What is behind a surface: nothing, holes with hard edges, or everything shines through.

```blood
pub enum ModelSheer { Solid, Holes, Glass }
```

```blood
pub struct ModelPaint {
    pub tint: u32 = WHITE
    pub rough: f32 = 1.0
    pub metal: f32 = 1.0
    pub glow: f32 = 0.0
    /// Its pictures, as numbers in `ModelFile.pictures`: the colour, then bumps, how rough (green) and metal (blue) it is, and where it glows.
    pub picture: Option<u64> = .None
    pub bumps: Option<u64> = .None
    pub bump: f32 = 1.0
    pub parts: Option<u64> = .None
    pub glows: Option<u64> = .None
    pub sheer: ModelSheer = .Solid
    /// Below this a dot is a hole.
    pub hole: f32 = 0.5
    pub both_sides: bool = false
    /// From the extras of the material: `"paint": "cartoon"`, or lacquer, skin, brushed.
    pub kind: PaintKind = .Usual
}
```

```blood
pub struct ModelPicture { pub image: Image, pub wrap: Wrap = Wrap {}, pub packed: Option<Squares> = .None }
```

A file that lies beside the model.

```blood
pub struct ModelBeside { pub name: str, pub bytes: Vec<u8> }
```

The files that belong to it and lie beside it.

```blood
pub fn ModelFile.wants(b: [u8]) -> Vec<str> fails { BadFile }
```

```blood
pub fn ModelFile.read(b: [u8], move beside: Vec<ModelBeside> = []) -> ModelFile fails { BadFile }
```

In [`games/gltf.blood`](../../games/gltf.blood).
