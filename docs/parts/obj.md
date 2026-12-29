# obj

Models as `.obj` files, with their `.mtl` file and its pictures beside them: `g.load_model("crate.obj")`. The oldest and simplest form, which every tool writes. It has no bones and no animations.

Read are corners, directions, places on the picture, and of the surfaces `Kd`, `Ke`, `Ns`, `map_Kd` (PNG). Faces with more than three corners are cut like a fan, so they have to bulge outwards everywhere.


The files with surfaces that it names.

```blood
pub fn ModelFile.obj_wants(b: [u8]) -> Vec<str>
```

The pictures that a file with surfaces names.

```blood
pub fn ModelFile.mtl_wants(text: str) -> Vec<str>
```

Reads it. `beside`: the files that `obj_wants` and `mtl_wants` name. Those that are missing are done without.

```blood
pub fn ModelFile.obj(b: [u8], beside: Vec<ModelBeside> = []) -> ModelFile fails { BadFile }
```

In [`games/obj.blood`](../../games/obj.blood).
