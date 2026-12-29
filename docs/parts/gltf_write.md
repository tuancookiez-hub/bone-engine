# gltf_write

Writes things as a glTF file (`.glb`), which Blender, Godot, Windows and most others open.

    let b = games.write_glb([games.GlbThing { name: "Crate", mesh: crate, place: games.v3(0.0, 0.5, 0.0), tint: games.tint(0.7, 0.5, 0.3) }])
    std.sys.Fs.write("level.glb", b)

Shapes, places and plain surfaces are kept: colour, rough, metal and glow. Pictures, bones and animations are not.


```blood
pub struct GlbThing { pub name: str, pub mesh: Mesh, pub place: V3 = V3 {}, pub spin: Spin = Spin {}, pub size: V3 = V3 { x: 1.0, y: 1.0, z: 1.0 }, pub tint: u32 = WHITE, pub kind: u32 = 0x99 }
```

```blood
pub fn write_glb(things: [GlbThing]) -> Vec<u8>
```

In [`games/gltf_write.blood`](../../games/gltf_write.blood).
