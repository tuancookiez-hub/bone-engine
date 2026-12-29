# body_joint

Joints in 2D: a pendulum, a drawbridge, a wheel with a motor, a rope, a spring.

    bodies.join(plank, games.BodyJoint.hinge(last_plank, x, y))                    // hangs `plank` on `last_plank` at this place on the page
    bodies.join(lamp, games.BodyJoint.hinge(games.NOBODY, x, y, -0.8, 0.8))        // on the page itself, turning that far to each side
    bodies.join(ball, games.BodyJoint.rope(hook, ball_x, ball_y, hook_x, hook_y))  // also `rod`, and `spring`

The joint belongs to the entity that is named first; put both bodies in their places before. For a second joint on the same body spawn an entity for it and use `join_as`.
Two that are joined do not touch each other, unless `meets` is set. Only bodies with `tips` turn around a hinge.

A motor: `if bodies.joints.find(wheel) is .Some(i) { bodies.joints.items[i].drive = 12.0; bodies.joints.items[i].force = 4000000.0 }`


```blood
pub enum BodyJointKind { Hinge, Spring }
```

```blood
pub struct BodyJoint {
    pub kind: BodyJointKind
    /// The other body, or `NOBODY` for the page.
    pub to: Entity = NOBODY
    /// The body that hangs on it. `join` fills it in.
    pub who: Entity = NOBODY
    /// Where it is tied to `who`, and to the other: on the page, at the moment of joining. A hinge has only the first.
    pub x: f32 = 0.0
    pub y: f32 = 0.0
    pub other_x: f32 = 0.0
    pub other_y: f32 = 0.0
    /// How far a hinge may turn, in radians to the right.
    pub low: f32 = -1000000.0
    pub high: f32 = 1000000.0
    /// The motor of a hinge: radians a second, and how strong it is (kilos times dots times dots a second for each second: weight, times gravity, times the arm). With `drive` 0 it is a brake.
    pub drive: f32 = 0.0
    pub force: f32 = 0.0
    /// How often it swings in a second, and how quickly it calms down: 0 never, 1 at once. A hinge with it springs back to where it was joined; a spring with 0 is a rod.
    pub stiff: f32 = 0.0
    pub damp: f32 = 0.5
    pub long: f32 = 0.0
    /// It only pulls.
    pub rope: bool = false
    /// It breaks when it is pulled harder than this: weight times gravity. 0: never.
    pub snap: f32 = 0.0
    pub meets: bool = false
    /// What the engine keeps.
    pub ax: f32 = 0.0
    pub ay: f32 = 0.0
    pub bx: f32 = 0.0
    pub by: f32 = 0.0
    pub base: f32 = 0.0
    pub kept: BodyKept = BodyKept {}
}
```

```blood
pub struct BodyKept { pub x: f32 = 0.0, pub y: f32 = 0.0, pub low: f32 = 0.0, pub high: f32 = 0.0, pub drive: f32 = 0.0, pub spring: f32 = 0.0 }
```

```blood
pub fn BodyJoint.hinge(to: Entity, x: f32, y: f32, low: f32 = -1000000.0, high: f32 = 1000000.0) -> BodyJoint
```

Holds the two as they are now.

```blood
pub fn BodyJoint.fixed(to: Entity, x: f32, y: f32) -> BodyJoint
```

From a place on the body to one on the other. As long as it is now.

```blood
pub fn BodyJoint.spring(to: Entity, x: f32, y: f32, other_x: f32, other_y: f32, stiff: f32 = 2.0, damp: f32 = 0.3) -> BodyJoint
```

```blood
pub fn BodyJoint.rod(to: Entity, x: f32, y: f32, other_x: f32, other_y: f32) -> BodyJoint
```

```blood
pub fn BodyJoint.rope(to: Entity, x: f32, y: f32, other_x: f32, other_y: f32) -> BodyJoint
```

Hangs a body on another one, or on the page. One that had a joint gets this one instead.

```blood
pub fn Bodies.join(mut w: Bodies, who: Entity, joint: BodyJoint)
```

The same, with the joint in the hands of an entity of its own.

```blood
pub fn Bodies.join_as(mut w: Bodies, owner: Entity, who: Entity, joint: BodyJoint)
```

```blood
pub fn Bodies.unjoin(mut w: Bodies, owner: Entity)
```

How far a hinge has turned since it was joined.

```blood
pub fn Bodies.turned(w: Bodies, owner: Entity) -> f32
```

Both ends of a joint on the page, for drawing a rope or a spring: on the other body, and on its own.

```blood
pub fn Bodies.ends(w: Bodies, owner: Entity) -> Option<(f32, f32, f32, f32)>
```

In [`games/body_joint.blood`](../../games/body_joint.blood).
