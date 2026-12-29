# skin_doll

Rag dolls: a figure falls down in the pose it has, limb by limb, as the physics wills.

    let doll = g.doll(mut hulls, mut all, man, m, place, spin, size)                         // m is its Mover: the doll begins in this very pose
    let doll = g.doll(mut hulls, mut all, man, m, place, spin, size, games.DollMaking { speed, weight: 80.0, bends: games.person_bends() })
    while g.next() { ...; g.show_doll(doll, hulls, clock.rest()) }                          // in place of show_moving
    hulls.push(doll.body("Chest"), kick, place)
    for e in doll.bodies() { all.remove(e) }                                                 // then sweep `hulls.list`

The limbs are found by themselves: every bone that holds enough of the model's corners becomes a body, small ones such as fingers go with the bone they hang on.


A joint that bends around one axis only, as a knee: which bone, the axis in the figure at rest, and how far back and forth, in radians from how it stands at rest.

```blood
pub struct DollBend { pub bone: str, pub axis: V3 = V3 { x: 1.0, y: 0.0, z: 0.0 }, pub low: f32 = 0.0, pub high: f32 = 2.2 }
```

```blood
pub struct DollMaking {
    /// All of it together, in kilos.
    pub weight: f32 = 75.0
    pub speed: V3 = V3 {}
    pub roll: V3 = V3 {}
    /// How far limbs lean and twist from the pose they begin in, in radians.
    pub lean: f32 = 0.9
    pub twist: f32 = 0.4
    /// How stiff the joints are: 0 is a wet towel.
    pub stiff: f32 = 2.0
    pub bends: Vec<DollBend> = []
    pub rough: f32 = 0.7
    /// As in `Hull`. The limbs of one doll do not touch each other when `meets` has not the bit of `layer`.
    pub layer: u32 = 0x40000000
    pub meets: u32 = 0xbfffffff
}
```

The knees and elbows of `games.person()`.

```blood
pub fn person_bends() -> Vec<DollBend>
```

```blood
pub struct Doll {
    pub figure: Figure
}
```

Makes bodies and joints for a figure, as it stands now with this `Mover`.

```blood
pub fn Game.doll(mut g: Game, mut hulls: Hulls, mut all: Entities, figure: Figure, mover: Mover, place: V3, spin: Spin = Spin
```

The body of a bone, `NOBODY` when it has none of its own.

```blood
pub fn Doll.body(d: Doll, bone: str) -> Entity
```

```blood
pub fn Doll.bodies(d: Doll) -> Vec<Entity>
```

Where the middle of it lies, for a camera.

```blood
pub fn Doll.place(d: Doll, hulls: Hulls) -> V3
```

Shows the figure as its limbs lie.

```blood
pub fn Game.show_doll(mut g: Game, doll: Doll, hulls: Hulls, rest: f32 = 1.0, tint: u32 = WHITE)
```

In [`games/skin_doll.blood`](../../games/skin_doll.blood).
