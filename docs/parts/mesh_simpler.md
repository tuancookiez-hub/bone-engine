# mesh_simpler

The same shape with fewer triangles, made by the engine, for things that are far away.

    let statue = g.model_far(mesh, paint)                             // like `model_in`, with three simpler ones behind it
    g.space.simpler = true                                            // from now on, every model with many triangles gets them, also those from files
    let low = mesh.simpler(0.25)                                      // a quarter of its triangles, for your own use

Which one is drawn follows from how large the thing is on the screen; games notice nothing of it. Corners are never moved, only left out, and edges of pictures and hard edges stay together.


Leaves corners out, those first whose absence is seen least, until about this share of the triangles is left. Some shapes cannot go that far.

```blood
pub fn Mesh.simpler(m: Mesh, share: f32) -> Mesh
```

A model with three simpler ones for when it is far away.

```blood
pub fn Game.model_far(mut g: Game, mesh: Mesh, paint: Paint) -> Model needs { Card, std.Unsafe }
```

The edges of a mesh as lines, to look for faults in it.

```blood
pub fn Game.wire(mut g: Game, mesh: Mesh, thing: Solid, tint: u32 = LINE_TINT, width: f32 = 1.0)
```

In [`games/mesh_simpler.blood`](../../games/mesh_simpler.blood).
