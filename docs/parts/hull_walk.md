# hull_walk

A character that walks: up slopes and steps, jumps, stands on lifts and turntables, slides along walls and pushes light things.

    hulls.walker(hero, games.v3(0.0, 0.0, 0.0))                       // where its feet are; `radius: 0.3, tall: 1.7, jump: 6.0` behind it changes it
    while clock.due() {
        hulls.walk(hero, games.v3(dx * 4.0f32, 0.0, dy * 4.0f32))      // metres a second; it goes on until it is told otherwise
        if jump { hulls.jump(hero) }
        hulls.step(clock.size)
    }
    g.solid(figure, hulls.figure(hero, clock.rest()))              // a figure whose feet are at 0 and that looks along -z

It is a body like others, so it is in `hulls.list` and in `touches`, and things that hit it move it. Its pill begins above the knees: what is lower than `climb` it steps over, and the legs
hold it at the right height. `hulls.walkers.get(hero)` tells whether it `stands` and what it stands `on`.


```blood
pub struct Walker {
    pub radius: f32 = 0.35
    pub tall: f32 = 1.8
    pub weight: f32 = 80.0
    /// The highest step it goes up without jumping.
    pub climb: f32 = 0.4
    /// The steepest slope it can walk on, in radians. On steeper ones it slides down.
    pub steep: f32 = 0.9
    /// The speed with which it jumps: v * v / 19.6 metres high.
    pub jump: f32 = 5.0
    /// How quickly it reaches its speed, on the ground and in the air, in metres a second for each second.
    pub quick: f32 = 50.0
    pub quick_air: f32 = 12.0
    /// The heaviest thing it can push, in kilos.
    pub pushes: f32 = 60.0
    /// How much of the gravity it feels.
    pub pull: f32 = 1.0
    /// How quickly it turns to where it walks, in radians a second.
    pub turns: f32 = 12.0
    /// From here on the engine writes. The speed it was asked for:
    pub want: V3 = V3 {}
    pub stands: bool = false
    /// What it stands on, and where the ground looks there.
    pub on: Entity = NOBODY
    pub ground: V3 = V3 { x: 0.0, y: 1.0, z: 0.0 }
    /// Where it looks, around the direction up. At 0 it looks away from you, along -z.
    pub face: f32 = 0.0
    /// Seconds since it stood, since it jumped, and for how long a wish to jump still holds.
    pub since: f32 = 0.0
    pub leap: f32 = 10.0
    pub wish: f32 = 0.0
}
```

Gives an entity a body that walks. Its feet are at `feet`.

```blood
pub fn Hulls.walker(mut w: Hulls, e: Entity, feet: V3, how: Walker = Walker
```

The speed at which it is to go, in metres a second. Up and down do not count.

```blood
pub fn Hulls.walk(mut w: Hulls, e: Entity, speed: V3)
```

It jumps when it stands, or did a moment ago, or will in a moment.

```blood
pub fn Hulls.jump(mut w: Hulls, e: Entity)
```

The place between its feet.

```blood
pub fn Hulls.feet(w: Hulls, e: Entity) -> V3
```

Where to draw a figure whose feet are at 0 and that looks along -z.

```blood
pub fn Hulls.figure(w: Hulls, e: Entity, rest: f32 = 1.0) -> Solid
```

How such a figure is to be turned.

```blood
pub fn Hulls.facing(w: Hulls, e: Entity) -> Spin
```

In [`games/hull_walk.blood`](../../games/hull_walk.blood).
