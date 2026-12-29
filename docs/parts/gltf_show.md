# gltf_show

Models from files, in the short way:

    let crate = g.load_model("crate.gltf")
    let fox = g.load_model("fox.glb")
    let run = g.motion(fox, "Run")
    let m = games.Mover.new()
    while g.next() {
        g.show_model(crate, games.v3(2.0, 0.0, 0.0))
        m.play(run, 0.3)
        m.step(g.step)
        g.show_moving(fox, m, games.v3(0.0, 0.0, 0.0), games.Spin {}, games.v3(0.02, 0.02, 0.02))
        g.solid(hat, g.bone_at(fox, m, head, games.v3(0.0, 0.0, 0.0), games.Spin {}, games.v3(0.02, 0.02, 0.02)))
        g.show()
    }

`head` is `g.bone(fox, "Head")`, or `g.hook(fox, "Head", place)` for a place given in the model at rest. Files are looked for as by `Game.image`. A thousand of the same model cost one order to the card for each of its materials.


A model that was loaded. Only a number, so it can be put into anything.

```blood
pub struct Figure { n: u32 }
```

A `.glb` file, or a `.gltf` file with what lies beside it. One that is missing or broken becomes a pink box, and the reason is written out.

```blood
pub fn Game.load_model(mut g: Game, name: str) -> Figure needs { Machine }
```

The same for a model that is in memory already, read or made up.

```blood
pub fn Game.add_model(mut g: Game, m: ModelFile, name: str = "model") -> Figure needs { Card, std.Unsafe }
```

Shows a model in the picture that is being made. One with bones stands at rest: `show_moving` lets it move.

```blood
pub fn Game.show_model(mut g: Game, figure: Figure, place: V3, spin: Spin = Spin
```

Shows a model in the pose that its `Mover` has.

```blood
pub fn Game.show_moving(mut g: Game, figure: Figure, mover: Mover, place: V3, spin: Spin = Spin
```

The box around a model at rest: its lowest corner and its highest.

```blood
pub fn Game.model_box(g: Game, figure: Figure) -> (V3, V3)
```

The names of all animations of a model.

```blood
pub fn Game.motions(g: Game, figure: Figure) -> Vec<str>
```

The names of all bones, and of all else in the tree of the file.

```blood
pub fn Game.bones(g: Game, figure: Figure) -> Vec<str>
```

An animation by its name. When there is none like that, it stands at rest, and that is written out.

```blood
pub fn Game.motion(g: Game, figure: Figure, name: str) -> Motion needs { std.sys.Stdio }
```

An animation by its number, in the order of `motions`.

```blood
pub fn Game.motion_at(g: Game, figure: Figure, n: u64) -> Motion
```

A bone and all that hangs on it, as a part of the body for `Mover.play_on`. `soft`: so many bones at its beginning go along only partly, so that the back does not break there.

```blood
pub fn Game.body_part(mut g: Game, figure: Figure, name: str, soft: u32 = 0) -> BodyPart needs { std.sys.Stdio }
```

The moments of an animation in which a hook comes down to the ground, for `Mover.passed`. `hook` is the sole of a foot, from `g.hook`.

```blood
pub fn Game.foot_falls(mut g: Game, figure: Figure, motion: Motion, hook: Hook) -> Vec<f32>
```

Another shape of a model by its name, for `Mover.melt`. When there is none like that, that is written out, and nothing will happen.

```blood
pub fn Game.melt(g: Game, figure: Figure, name: str) -> Melt needs { std.sys.Stdio }
```

```blood
pub fn Game.melts(g: Game, figure: Figure) -> Vec<str>
```

A place on a bone where something can hang, in the bone's own directions and the measure of the file.

```blood
pub struct Hook { pub bone: u32 = NO_BONE, pub place: V3 = V3 {}, pub spin: Spin = Spin {} }
```

A bone by its name, for `bone_at`. When there is none like that, that is written out, and the place of the model itself is meant.

```blood
pub fn Game.bone(g: Game, figure: Figure, name: str) -> Hook needs { std.sys.Stdio }
```

The same for a place given in the model at rest, in the measure of the file: `g.hook(fox, "Head", games.v3(0.0, 80.0, 60.0))`. From then on it goes with the bone. Nobody has to know how the bone itself lies.

```blood
pub fn Game.hook(g: Game, figure: Figure, name: str, place: V3, spin: Spin = Spin {}) -> Hook needs { std.sys.Stdio }
```

A thing that stands where a hook is and turns with it: `g.solid(sword, g.bone_at(fox, m, hand, place, spin, size))`, with the same place, spin and size as the figure. The thing has a size of its own.

```blood
pub fn Game.bone_at(mut g: Game, figure: Figure, mover: Mover, hook: Hook, place: V3, spin: Spin = Spin
```

In [`games/gltf_show.blood`](../../games/gltf_show.blood).
