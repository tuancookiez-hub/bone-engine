# hull_joint

Joints in 3D: a chain, a door, a lift, a car, a rag doll.

    hulls.join(link, games.HullJoint.ball(last_link, place))                                   // hangs `link` on `last_link` at this place in the world
    hulls.join(lamp, games.HullJoint.ball(games.NOBODY, place))                                // on the world itself
    hulls.join(door, games.HullJoint.hinge(frame, place, games.v3(0.0, 1.0, 0.0), -1.6, 1.6))  // turns around an axis, that far to each side
    hulls.join(wheel, games.HullJoint.wheel(car, place, games.v3(1.0, 0.0, 0.0)))              // turns, and sits on a spring

The joint belongs to the entity that is named first; put both bodies in their places before. For a second joint on the same body spawn an entity for it and use `join_as`.
Two that are joined do not touch each other, unless `meets` is set.

Motors are fields that may change at any time, in `hulls.joints`:

    if hulls.joints.find(wheel) is .Some(i) { hulls.joints.items[i].drive = 20.0; hulls.joints.items[i].force = 300.0; hulls.joints.items[i].steer = 0.4 }


```blood
pub enum HullJointKind {
    /// Turns every way around a place. `high` limits how far it bends, `twist` how far it turns around its own `axis`.
    Ball,
    /// Turns around `axis` only, from `low` to `high` radians.
    Hinge,
    /// Slides along `axis` only, from `low` to `high` metres.
    Slider,
    Fixed,
    /// Holds two places `long` metres apart: with `stiff` 0 like a rod, else like a spring that swings `stiff` times a second. With `rope` it only pulls.
    Spring,
    /// Turns around `axis`, and goes up and down along `up` on a spring, by `high` metres at most. `steer` turns the axis around `up`.
    Wheel,
}
```

```blood
pub struct HullJoint {
    pub kind: HullJointKind
    /// The other body, or `NOBODY` for the world.
    pub to: Entity = NOBODY
    /// The body that hangs on it. `join` fills it in.
    pub who: Entity = NOBODY
    /// Where the joint is, in the world, at the moment of joining. For a spring: where it is tied to `who`, and to the other.
    pub at: V3 = V3 {}
    pub at_other: V3 = V3 {}
    pub axis: V3 = V3 { x: 0.0, y: 1.0, z: 0.0 }
    pub up: V3 = V3 { x: 0.0, y: 1.0, z: 0.0 }
    pub low: f32 = -1000000.0
    pub high: f32 = 1000000.0
    pub twist: f32 = 1000000.0
    /// The motor of a hinge or wheel (radians a second) or slider (metres a second), and how strong it is. With `drive` 0 it is a brake. On a ball `force` is stiffness, like that of a neck.
    pub drive: f32 = 0.0
    pub force: f32 = 0.0
    pub steer: f32 = 0.0
    /// How often a spring swings in a second, and how quickly it calms down: 0 never, 1 at once.
    pub stiff: f32 = 0.0
    pub damp: f32 = 0.5
    pub long: f32 = 0.0
    pub rope: bool = false
    /// It breaks when it is pulled harder than so many newtons. 0: never.
    pub snap: f32 = 0.0
    /// The two also touch each other.
    pub meets: bool = false
    /// What the engine keeps: how both sit on the joint, and how hard it pulled.
    pub set: HullSet = HullSet {}
    pub kept: HullKept = HullKept {}
}
```

The joint as each body sees it: a place and two directions, for `to` and for `who`, and how they were turned to each other.

```blood
pub struct HullSet { pub a: V3 = V3 {}, pub b: V3 = V3 {}, pub axis_a: V3 = V3 {}, pub axis_b: V3 = V3 {}, pub side_a: V3 = V3 {}, pub side_b: V3 = V3 {}, pub up: V3 = V3 {}, pub base: Spin = Spin {} }
```

```blood
pub struct HullKept { pub line: V3 = V3 {}, pub turn: V3 = V3 {}, pub soft: V3 = V3 {}, pub low: f32 = 0.0, pub high: f32 = 0.0, pub twist_low: f32 = 0.0, pub twist_high: f32 = 0.0, pub drive: f32 = 0.0, pub spring: f32 = 0.0 }
```

`bend`: how far it may lean from where it is now, `twist`: how far it may turn around `axis`, the direction in which the limb goes.

```blood
pub fn HullJoint.ball(to: Entity, at: V3, axis: V3 = V3
```

```blood
pub fn HullJoint.hinge(to: Entity, at: V3, axis: V3, low: f32 = -1000000.0, high: f32 = 1000000.0) -> HullJoint
```

```blood
pub fn HullJoint.slider(to: Entity, at: V3, axis: V3, low: f32 = -1000000.0, high: f32 = 1000000.0) -> HullJoint
```

```blood
pub fn HullJoint.fixed(to: Entity, at: V3) -> HullJoint
```

From a place on the body itself to one on the other. As long as it is now.

```blood
pub fn HullJoint.spring(to: Entity, at: V3, at_other: V3, stiff: f32 = 2.0, damp: f32 = 0.3) -> HullJoint
```

```blood
pub fn HullJoint.rod(to: Entity, at: V3, at_other: V3) -> HullJoint
```

```blood
pub fn HullJoint.rope(to: Entity, at: V3, at_other: V3) -> HullJoint
```

```blood
pub fn HullJoint.wheel(car: Entity, at: V3, axis: V3, travel: f32 = 0.2) -> HullJoint
```

Hangs a body on another one, or on the world. One that had a joint gets this one instead.

```blood
pub fn Hulls.join(mut w: Hulls, who: Entity, joint: HullJoint)
```

The same, with the joint in the hands of an entity of its own.

```blood
pub fn Hulls.join_as(mut w: Hulls, owner: Entity, who: Entity, joint: HullJoint)
```

Takes the joint of an entity away.

```blood
pub fn Hulls.unjoin(mut w: Hulls, owner: Entity)
```

How far a hinge or a wheel has turned since it was joined, or how far a slider has gone.

```blood
pub fn Hulls.turned(w: Hulls, owner: Entity) -> f32
```

In [`games/hull_joint.blood`](../../games/hull_joint.blood).
