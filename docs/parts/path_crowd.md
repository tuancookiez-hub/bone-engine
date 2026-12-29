# path_crowd

Many who walk at the same time, each to a place of his own: they find their ways, keep apart, and look for another way when a door shuts.

    let crowd = games.PathCrowd.new()
    crowd.add(e, place)                                             // or add(e, place, games.PathWalker { quick: 2.0, wide: 0.4 })
    crowd.send(e, goal)
    while clock.due() { crowd.step(mut ground, clock.size) }        // `ground` is a games.PathGround
    if crowd.list.get(e) is .Some(k) { g.show_moving(man, mover, k.place, games.Spin.around(up, k.face)) }        // looks along -z at face 0, as walkers do

`k.pace` is how quickly he goes, for his legs. `crowd.there(e)` tells that he has arrived.

Characters of the physics (`hulls.walker`) go by the same crowd: `crowd.step_hulls(mut ground, mut hulls, clock.size)` tells each of them where to walk. Then they also push things and
ride lifts. The player is somebody to keep clear of, without a goal: `crowd.add(hero, feet, games.PathWalker { yields: false })`, and `crowd.put_at(hero, feet)` in each step.


```blood
pub struct PathWalker {
    pub place: V3 = V3 {}
    /// Metres a second when nothing is in the way, and how fast that is reached.
    pub quick: f32 = 1.4
    pub swift: f32 = 6.0
    /// Half his width, for keeping apart from others.
    pub wide: f32 = 0.35
    /// Goes out of others' way. One that does not is a player, or a cart.
    pub yields: bool = true
    /// How near counts as there.
    pub close: f32 = 0.25
    /// From here on the crowd writes. His speed, how long that is, and where he looks: around the direction up, along -z at 0.
    pub speed: V3 = V3 {}
    pub pace: f32 = 0.0
    pub face: f32 = 0.0
    pub goal: V3 = V3 {}
    pub goes: bool = false
    /// The goal cannot be reached. He goes as near to it as he can.
    pub lost: bool = false
}
```

```blood
pub struct PathCrowd {
    pub list: Parts<PathWalker> = Parts.new()
    /// How many ways are worked out in one step. The others wait for the next one, so that no picture comes late.
    pub finds: u32 = 8
    /// How many seconds they look ahead when they keep out of each other's way.
    pub ahead: f32 = 2.0
}
```

```blood
pub fn PathCrowd.new() -> PathCrowd
```

```blood
pub fn PathCrowd.add(mut c: PathCrowd, who: Entity, place: V3, how: PathWalker = PathWalker
```

Sends somebody somewhere. The same goal again costs nothing, so this may be said in each step.

```blood
pub fn PathCrowd.send(mut c: PathCrowd, who: Entity, goal: V3)
```

```blood
pub fn PathCrowd.stop(mut c: PathCrowd, who: Entity)
```

Whether he has come to where he was sent, or as near as he can.

```blood
pub fn PathCrowd.there(c: PathCrowd, who: Entity) -> bool
```

Puts somebody somewhere by hand.

```blood
pub fn PathCrowd.put_at(mut c: PathCrowd, who: Entity, place: V3, speed: V3 = V3
```

Everybody goes on by one step.

```blood
pub fn PathCrowd.step(mut c: PathCrowd, mut ground: PathGround, step: f32)
```

The same for those who are walkers of the physics. It reads where they stand, and tells them where to go; call `hulls.step` after it.

```blood
pub fn PathCrowd.step_hulls(mut c: PathCrowd, mut ground: PathGround, mut hulls: Hulls, step: f32)
```

In [`games/path_crowd.blood`](../../games/path_crowd.blood).
