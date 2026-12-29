# scene_place

Where the things of a scene really stand, after everything they hang on.


A place in the world and on the page: the first three for things in 3D, `spot` for those in 2D, which are drawn in the order of `depth`.

```blood
pub struct ScenePlace { pub place: V3 = V3 {}, pub spin: Spin = Spin {}, pub zoom: f32 = 1.0, pub spot: Spot = Spot { x: 0.0, y: 0.0, turn: 0.0, size: 1.0 }, pub depth: f32 = 0.0 }
```

Degrees around x, y and z as a turn: first z, then x, then y.

```blood
pub fn scene_spin(turn: V3) -> Spin
```

The other way round.

```blood
pub fn scene_degrees(q: Spin) -> V3
```

The turn that takes `q` back.

```blood
pub fn scene_back(q: Spin) -> Spin
```

The place of a thing whose parent stands at `up`.

```blood
pub fn SceneThing.place(t: SceneThing, up: ScenePlace) -> ScenePlace
```

Where a place of the world is, told from `up`.

```blood
pub fn ScenePlace.told(up: ScenePlace, place: V3) -> V3
```

The place of each thing. Parents come first in the list, so one walk is enough.

```blood
pub fn scene_places(things: [SceneThing], mut out: Vec<ScenePlace>)
```

Changes `t` so that it stands at `at`, though it hangs on `up` now: for things that get another parent and stay where they are.

```blood
pub fn SceneThing.stay(mut t: SceneThing, at: ScenePlace, up: ScenePlace)
```

In [`games/scene_place.blood`](../../games/scene_place.blood).
