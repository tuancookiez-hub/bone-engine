# figure_made

Figures with bones that are put together in code, without a file: for a first trial of a game, for robots, and for everything that a program can shape better than a hand.

    let m = games.ModelFile {}
    let paint = m.add_paint(games.ModelPaint { rough: 0.6, metal: 0.0 })
    let arm = m.add_bone("Arm", "", games.v3(0.0, 1.0, 0.0))                 // name, name of its parent, place in the figure at rest
    m.add_limb(arm, mesh, paint)                                             // the corners as they stand at rest
    let wave = m.add_motion("Wave")
    m.add_turns(wave, arm, [(0.0, games.Spin {}), (0.5, up), (1.0, games.Spin {})])        // seconds, and how it is turned then
    m.add_melt("Fat", paint) { p => p.times(1.2) }                           // another shape: where each corner goes to
    let robot = g.add_model(m)

A whole person who walks, runs and waves is in `games/figure_person.blood`.


```blood
pub fn ModelFile.add_paint(mut m: ModelFile, paint: ModelPaint) -> u64
```

A bone that hangs on another one, which has to be there already. `place` is where it turns, in the whole figure at rest.

```blood
pub fn ModelFile.add_bone(mut m: ModelFile, name: str, parent: str, place: V3) -> u32
```

A shape that goes with a bone. Its corners stand where they are in the figure at rest, and may have a `tint` each.

```blood
pub fn ModelFile.add_limb(mut m: ModelFile, bone: u32, mesh: Mesh, paint: u64 = 0)
```

An animation. It is as long as the last moment of what is added to it.

```blood
pub fn ModelFile.add_motion(mut m: ModelFile, name: str) -> Motion
```

How a bone is turned at certain moments. All of one animation has to be added before the next begins.

```blood
pub fn ModelFile.add_turns(mut m: ModelFile, motion: Motion, bone: u32, turns: [(f32, Spin)])
```

Where a bone is at certain moments, as seen from its parent and from where it is at rest.

```blood
pub fn ModelFile.add_places(mut m: ModelFile, motion: Motion, bone: u32, places: [(f32, V3)])
```

Another shape for one part, after all its limbs are there: `to` tells for each corner where it goes, in the figure at rest.

```blood
pub fn ModelFile.add_melt(mut m: ModelFile, name: str, paint: u64, to: |V3| -> V3)
```

The same shape somewhere else, in another colour. First stretched, then turned, then moved.

```blood
pub fn Mesh.placed(m: Mesh, place: V3, spin: Spin = Spin
```

A rod with round ends from one place to another, as thick at each end as is said: an arm, a neck, a branch.

```blood
pub fn Mesh.limb(from: V3, to: V3, thick: f32, thin: f32, tint: u32 = WHITE) -> Mesh
```

In [`games/figure_made.blood`](../../games/figure_made.blood).
