# scene_mesh

The round shapes a scene can have besides box, ball and floor. All fit into a box of one metre.


The shape of a kind. A model has its own; until it is there a box stands for it.

```blood
pub fn SceneKind.mesh(k: SceneKind) -> Mesh
```

The box around a mesh: its lowest and its highest corner.

```blood
pub fn Mesh.room(m: Mesh) -> (V3, V3)
```

How far along `way` a line from `from` first meets the front of a triangle. In lengths of `way`.

```blood
pub fn Mesh.hit(m: Mesh, from: V3, way: V3) -> Option<f32>
```

In [`games/scene_mesh.blood`](../../games/scene_mesh.blood).
