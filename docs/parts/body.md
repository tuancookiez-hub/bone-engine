# body

Simple physics: speed, gravity, friction, bounce and weight, for circles, boxes and turned boxes.

    let bodies = games.Bodies.new(1200.0)
    bodies.list.put(floor, games.Body.wall(640.0, 700.0, 1280.0, 40.0))
    bodies.list.put(crate, games.Body.box(600.0, 100.0, 40.0, 40.0))
    bodies.list.put(ball, games.Body { bounce: 0.7, ..games.Body.ball(640.0, 0.0, 16.0) })

    while clock.due() { bodies.step(clock.size) }                      // always the same step, see games/clock.blood
    for t in bodies.touches { if t.fresh && t.hard > 300.0f32 { thud(t.x, t.y) } }
    bodies.list.sweep(all)                                             // after entities were removed

Read and change a body in `bodies.list.items`, for example its speed `dx`, `dy`. What has weight 0 is not pushed by anything; with a speed it is a lift or a
moving platform and carries what stands on it.

Bodies do not begin to turn when they are pushed: a crate on an edge stays upright, and a ball slides with friction instead of rolling (give it `rough: 0.0`). That is what
heroes and platforms want. For things that tip over, roll and sleep when they have come to rest, say so:

    bodies.list.put(crate, games.Body.box(600.0, 100.0, 40.0, 40.0).loose())

Joints between bodies are in `games/body_joint.blood`.

Lengths are dots on the page. In a game that counts in metres, make `slack` and `pull_y` smaller too.


```blood
pub struct Body {
    pub x: f32
    pub y: f32
    /// Speed, in dots a second.
    pub dx: f32 = 0.0
    pub dy: f32 = 0.0
    pub w: f32
    pub h: f32
    pub turn: f32 = 0.0
    pub round: bool = false
    /// 0: fixed.
    pub weight: f32 = 1.0
    /// Friction, from 0 (ice) to 1 and more. Of two that touch, something in between counts.
    pub rough: f32 = 0.4
    /// How much of the speed comes back, from 0 to 1. Of two that touch, the larger counts.
    pub bounce: f32 = 0.0
    /// How much of the gravity it feels: 0 for a bird, -0.2 for a balloon.
    pub pull: f32 = 1.0
    /// How much of its speed the air takes in a second, about.
    pub drag: f32 = 0.0
    /// Two bodies meet when each one's `meets` has a bit of the other's `layer`.
    pub layer: u32 = 1
    pub meets: u32 = 0xffffffff
    /// Only tells in `touches` what is inside it, and stops nothing: a door, a coin, a pool of lava.
    pub hollow: bool = false
    /// Whether it stood on something after the last step.
    pub stands: bool = false
    /// Turns when it is pushed beside its middle, so it tips over and rolls.
    pub tips: bool = false
    /// How quickly it turns to the right, in radians a second. Also turns what has weight 0: a mill, a turntable.
    pub spin: f32 = 0.0
    /// How much of its turning the air takes in a second, about.
    pub spin_drag: f32 = 0.3
    /// Sleeps once it has come to rest, until something comes to it.
    pub sleeps: bool = false
    pub asleep: bool = false
    /// For how long it has hardly moved, and with whom it fell asleep. The engine looks after these.
    pub calm: f32 = 0.0
    pub pile: u32 = 0
    /// Other corners than those of a box: `Body.free` and `Body.pill` in `games/body_free.blood`.
    pub free: Corners = Corners {}
}
```

```blood
pub fn Body.ball(x: f32, y: f32, r: f32, weight: f32 = 1.0) -> Body
```

```blood
pub fn Body.box(x: f32, y: f32, w: f32, h: f32, weight: f32 = 1.0) -> Body
```

The same body, but it tips over, rolls, and sleeps when it has come to rest.

```blood
pub fn Body.loose(b: Body) -> Body
```

A box that nothing moves.

```blood
pub fn Body.wall(x: f32, y: f32, w: f32, h: f32, turn: f32 = 0.0) -> Body
```

```blood
pub fn Body.shape(b: Body) -> Shape
```

Two that touched in the last step. `(dx, dy)` is the direction from `a` to `b`.

```blood
pub struct Touching {
    pub a: Entity
    pub b: Entity
    pub x: f32
    pub y: f32
    pub dx: f32
    pub dy: f32
    /// How quickly they came together, in dots a second.
    pub hard: f32
    /// Not in the step before.
    pub fresh: bool
    /// How hard they pressed on each other at the end of the step: weight times gravity for one that lies on something.
    pub force: f32
}
```

Two that touched in the step before and no longer do.

```blood
pub struct Parting { pub a: Entity, pub b: Entity }
```

```blood
pub struct Bodies {
    pub list: Parts<Body> = Parts.new()
    /// Gravity, in dots a second for each second.
    pub pull_x: f32 = 0.0
    pub pull_y: f32 = 1200.0
    /// How deep two may overlap without being pushed apart. That keeps stacks calm.
    pub slack: f32 = 0.5
    /// One step is done in so many smaller ones. More of them make high stacks stiffer, and cost time.
    pub parts: u32 = 4
    pub touches: Vec<Touching> = []
    pub partings: Vec<Parting> = []
    pub joints: Parts<BodyJoint> = Parts.new()
    /// Joints that broke in the last step, see `BodyJoint.snap`.
    pub snapped: Vec<Entity> = []
}
```

With this gravity: about 1200 for a game seen from the side, 0 for one seen from above.

```blood
pub fn Bodies.new(pull_y: f32) -> Bodies
```

One step. Give it the same time each step.

```blood
pub fn Bodies.step(mut w: Bodies, step: f32)
```

The same on all cores, for many hundreds of bodies that press on each other. What hangs together stays together, so the result does not depend on how many cores there are; it differs a little from that of `step`, so use one of them all the time. With joints it does the same as `step`.

```blood
pub fn Bodies.step_all(mut w: Bodies, step: f32) needs { std.tasks.Tasks }
```

In [`games/body.blood`](../../games/body.blood).
