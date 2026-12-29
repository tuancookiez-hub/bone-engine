# skin_reach

Heads that look at a place, hands that reach for one, and feet that stand on the ground, whatever the animation does. Said for each picture, after `Mover.step`:

    let head = g.hook(man, "Head", games.v3(0.0, 1.7, 0.1))        // the eyes, as the model stands at rest
    let hand = g.hook(man, "Hand.R", games.v3(-0.7, 1.4, 0.0))     // the palm
    let foot = g.hook(man, "Foot.L", games.v3(0.1, 0.0, 0.0))      // the sole

    m.step(g.step)
    m.look(head, cat, 0.8)                                         // 0.8 of the way there. Never farther round than 1.2 radians, or what is given as the last number
    m.reach(hand, door_knob)                                       // arm and forearm bend as they must. `bend: V3` says where the elbow is to point
    m.stand(foot, place, way)                                      // on a slope or a step that looks to `way`
    g.show_moving(man, m, place, spin, size)

Places are those of the world. The model looks along z, as glTF has it; for one that does not, give the hook another `spin`. For arms and legs it counts which bone is whose parent:
the two above the hand bend, so a hook on a finger would not do.


Turns a bone so that what sits on the hook looks at a place. `most`: never farther round than so many radians.

```blood
pub fn Mover.look(mut m: Mover, head: Hook, at: V3, share: f32 = 1.0, most: f32 = 1.2)
```

Bends the two bones above the hook's so that it comes to a place, or as near as they are long. `bend`: where elbow or knee point to. Without it they bend as they do already.

```blood
pub fn Mover.reach(mut m: Mover, hand: Hook, at: V3, share: f32 = 1.0, bend: V3 = V3
```

The same for a foot, which lies flat on ground that looks to `way`.

```blood
pub fn Mover.stand(mut m: Mover, foot: Hook, at: V3, way: V3 = V3
```

The shortest turn from one direction to another.

```blood
pub fn Spin.between(from: V3, to: V3) -> Spin
```

Between two turns: 0 is the first, 1 the other, the short way round.

```blood
pub fn Spin.toward(from: Spin, to: Spin, share: f32) -> Spin
```

In [`games/skin_reach.blood`](../../games/skin_reach.blood).
