# hull

Physics in 3D: things that fall, tip over, roll, stack, slide and come to rest. Metres, kilos and seconds.

    let hulls = games.Hulls.new()
    hulls.list.put(floor, games.Hull.wall(games.v3(0.0, -0.5, 0.0), games.v3(40.0, 1.0, 40.0)))
    hulls.list.put(crate, games.Hull.box(games.v3(0.0, 3.0, 0.0), games.v3(1.0, 1.0, 1.0), 20.0))
    hulls.list.put(ball, games.Hull { bounce: 0.6, ..games.Hull.ball(games.v3(0.2, 6.0, 0.0), 0.5, 5.0) })

    while clock.due() { hulls.step(clock.size) }                      // always the same step, see games/clock.blood
    for i in 0..hulls.list.len() { g.solid(cube, games.Solid { size: hulls.list.items[i].size, ..hulls.seen(i, clock.rest()) }) }
    for t in hulls.touches { if t.fresh && t.hard > 3.0f32 { thud(t.place) } }
    hulls.list.sweep(all)                                             // after entities were removed

With hundreds of things call `step_all` in place of `step`: it does the same on all cores of the processor.

Convex shapes, and bodies of several pieces, are in `hull_shape`, ground from a mesh in `hull_ground`, joints in `hull_joint`, a character that walks in `hull_walk`, rays and other questions in `hull_ask`.

What has weight 0 is not pushed by anything; with a speed it is a lift or a moving platform and carries what stands on it. Things that have come to rest sleep until something
comes to them. Changing their speed wakes them; after moving one by hand, or the wall it leans on, call `hulls.wake(e)`.


```blood
pub struct Hull {
    pub place: V3
    pub spin: Spin = Spin {}
    /// Metres a second.
    pub speed: V3 = V3 {}
    /// How it is turning: around this direction, as many radians a second as it is long.
    pub roll: V3 = V3 {}
    pub form: HullForm = .Box
    /// The whole size, as told at `HullForm`.
    pub size: V3 = V3 { x: 1.0, y: 1.0, z: 1.0 }
    /// The number from `Hulls.points` or `Hulls.ground`.
    pub shape: u32 = 0
    /// Kilos. 0: fixed.
    pub weight: f32 = 1.0
    /// Friction, from 0 (ice) to 1 and more. Of two that touch, something in between counts.
    pub rough: f32 = 0.6
    /// How much of the speed comes back, from 0 to 1. Of two that touch, the larger counts.
    pub bounce: f32 = 0.0
    /// How much of the gravity it feels: 0 for a bird, -0.2 for a balloon.
    pub pull: f32 = 1.0
    /// How much of its speed, and of its turning, the air takes in a second, about.
    pub drag: f32 = 0.0
    pub roll_drag: f32 = 0.3
    /// Two bodies meet when each one's `meets` has a bit of the other's `layer`.
    pub layer: u32 = 1
    pub meets: u32 = 0xffffffff
    /// Only tells in `touches` what is inside it, and stops nothing: a door, a coin, a pool of lava.
    pub hollow: bool = false
    /// Never turns by itself.
    pub upright: bool = false
    /// Never sleeps.
    pub restless: bool = false
    /// Whether it stood on something after the last step.
    pub stands: bool = false
    pub asleep: bool = false
    /// The heaviest thing it can push, in kilos; to heavier ones it is as nothing. 0: everything, by its weight.
    pub pushes: f32 = 0.0
    /// The lower so many metres of a pill go through solid things. `Walker` needs that for its steps.
    pub legs: f32 = 0.0
    /// For how long it has hardly moved, and with whom it fell asleep. The engine looks after these.
    pub calm: f32 = 0.0
    pub pile: u32 = 0
}
```

```blood
pub fn Hull.box(place: V3, size: V3, weight: f32 = 1.0) -> Hull
```

```blood
pub fn Hull.ball(place: V3, radius: f32, weight: f32 = 1.0) -> Hull
```

Upright, with round ends. `tall` is its whole height.

```blood
pub fn Hull.pill(place: V3, radius: f32, tall: f32, weight: f32 = 1.0) -> Hull
```

A box that nothing moves.

```blood
pub fn Hull.wall(place: V3, size: V3, spin: Spin = Spin
```

A convex shape, or ground, by its number. Ground never moves, whatever its weight.

```blood
pub fn Hull.of(shape: u32, place: V3, weight: f32 = 1.0) -> Hull
```

Two that touched in the last step.

```blood
pub struct HullTouching {
    pub a: Entity
    pub b: Entity
    pub place: V3
    /// From `a` to `b`, of length 1.
    pub way: V3
    /// How quickly they came together, in metres a second.
    pub hard: f32
    /// How hard they pressed on each other, in newtons: about 10 for each kilo that rests on something.
    pub force: f32
    /// Not in the step before.
    pub fresh: bool
}
```

```blood
pub struct Hulls {
    pub list: Parts<Hull> = Parts.new()
    /// Gravity, in metres a second for each second.
    pub pull: V3 = V3 { x: 0.0, y: -9.81, z: 0.0 }
    /// One step is done in so many smaller ones. More of them make high stacks and long chains stiffer, and cost time.
    pub parts: u32 = 4
    /// How deep two may overlap without being pushed apart. That keeps stacks calm.
    pub slack: f32 = 0.004
    pub touches: Vec<HullTouching> = []
    /// Those that touched in the step before and no longer do.
    pub partings: Vec<Parting> = []
    pub joints: Parts<HullJoint> = Parts.new()
    /// Joints that broke in the last step, see `HullJoint.snap`.
    pub snapped: Vec<Entity> = []
    pub walkers: Parts<Walker> = Parts.new()
    /// Water, see `games/hull_water.blood`, and who is in it.
    pub waters: Vec<HullWater> = []
    pub wet: Parts<HullWet> = Parts.new()
    /// Seconds since the first step.
    pub time: f32 = 0.0
    /// Cars, see `games/hull_car.blood`.
    pub cars: Parts<HullCar> = Parts.new()
}
```

```blood
pub fn Hulls.new() -> Hulls
```

Where to draw the body at this index of `list`: between the last step and this one, by `Clock.rest`, so that it moves smoothly at any number of pictures a second.

```blood
pub fn Hulls.seen(w: Hulls, i: u64, rest: f32 = 1.0) -> Solid
```

Wakes a sleeping body and everything it fell asleep with.

```blood
pub fn Hulls.wake(mut w: Hulls, e: Entity)
```

A sudden push in kilos times metres a second, at a place in the world: a kick, a shot. Beside its middle it also turns the thing.

```blood
pub fn Hulls.push(mut w: Hulls, e: Entity, push: V3, at: V3)
```

Throws everything around a place outwards, the nearest the hardest: with `speed` metres a second there, and none at `reach`.

```blood
pub fn Hulls.blast(mut w: Hulls, at: V3, reach: f32, speed: f32)
```

One step. Give it the same time each step.

```blood
pub fn Hulls.step(mut w: Hulls, step: f32)
```

The same on all cores, for hundreds of things that move. The result is the same as that of `step`, to the last bit, on every PC with any number of cores.

```blood
pub fn Hulls.step_all(mut w: Hulls, step: f32) needs { std.tasks.Tasks }
```

In [`games/hull.blood`](../../games/hull.blood).
