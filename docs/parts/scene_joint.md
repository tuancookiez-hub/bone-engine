# scene_joint

Joints of a scene: a thing of its own that ties one body to another, or to the world. In the file:

    joint "Door hinge"
        at 1 1 0
        of "Door"
        to "Frame"                     // without this line it hangs on the world
        low -90
        high 90

A hinge turns around the joint's own upright axis, and sits where the joint stands; so do `ball` and `fixed`. `rope`, `rod` and `spring` go from the middle of
the one to the middle of the other, or to where the joint stands, and are drawn when they are `thick`.


Both ends of a rope, rod or spring, in the world or on the page (then `z` is 0).

```blood
pub fn Level.ends(l: Level, i: u64) -> Option<(V3, V3)>
```

Lets go of a joint while it plays: a rope that is cut.

```blood
pub fn Level.untie(mut l: Level, i: u64)
```

In [`games/scene_joint.blood`](../../games/scene_joint.blood).
