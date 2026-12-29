# path_jump

Jumps, ladders, lifts and doors that take somebody from one place to another without walking.

    ground.jumps.push(games.PathJump { from: roof, to: street, cost: 6.0, back: false })
    let way = ground.find(place, goal)
    if ground.jumps_now(way, place) is .Some(j) { ... he stands where `j` begins: let him jump, climb, or wait for the lift; then `way.next += 1` ... }

`cost` is in metres of walking. A ground is for one width of walker: make one more for giants, with `games.PathMaking { wide: 2.0 }`.


```blood
pub struct PathJump { pub from: V3, pub to: V3, pub cost: f32 = 3.0, pub back: bool = true }
```

The jump that somebody on this way has to take now, turned so that it begins where he stands.

```blood
pub fn PathGround.jumps_now(p: PathGround, way: PathWay, place: V3) -> Option<PathJump>
```

In [`games/path_jump.blood`](../../games/path_jump.blood).
