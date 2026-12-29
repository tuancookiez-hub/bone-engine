# hull_car

Cars, ready to drive: an engine, brakes, steering, springs and tyres that grip until they slide.

    hulls.list.put(car, games.Hull.box(games.v3(0.0, 1.0, 0.0), games.v3(1.8, 0.6, 4.0), 1100.0))       // the body, looking along -z. A `hulls.group` does as well
    hulls.car(car, games.HullCar.four(1.6, 2.5, 0.34, -0.25))                                        // from wheel to wheel across and along, radius, how far below the middle the axles are
    while clock.due() { hulls.drive(car, gas, turn, brake); hulls.step(clock.size) }              // gas and turn from -1 to 1, brake from 0 to 1. Less gas than 0 goes backwards
    g.solid(body, hulls.seen(i, clock.rest()))
    for n in 0u64..4 { g.solid(wheel, hulls.wheel(car, n, clock.rest())) }                       // the axle of the wheel lies along x

Everything can be set: `games.HullCar { power: 200000.0, grip: 1.4, ..games.HullCar.four(...) }`, also each wheel, up to six. `hulls.cars.get(car)` tells `pace`, `gear` and `turning` for the sound of
the engine, and for each wheel whether it `slides`, for smoke and marks. A wheel is felt as a thick ray, so it needs no body of its own. For wheels that are bodies see `HullJoint.wheel`.


```blood
pub struct CarWheel {
    /// Where its axle is when the car stands, as the body sees it.
    pub place: V3 = V3 {}
    pub radius: f32 = 0.34
    /// How much of the steering it takes: 1 in front, 0 behind, -0.3 for one that steers against it.
    pub steers: f32 = 0.0
    pub drives: bool = true
    /// Stopped by the hand brake.
    pub holds: bool = false
    /// From here on the engine writes: how far it is pressed up, how it is turned, whether it stands, on what, and whether it slides.
    pub up: f32 = 0.0
    pub turned: f32 = 0.0
    pub stands: bool = false
    pub on: Entity = NOBODY
    pub slides: bool = false
    /// Where it touches the ground.
    pub touch: V3 = V3 {}
}
```

```blood
pub struct HullCar {
    pub wheels: [CarWheel; 6] = [CarWheel {}; 6]
    pub count: u64 = 4
    /// The engine in watts, 736 for each horsepower, and the most it pushes at the start, in metres a second for each second.
    pub power: f32 = 90000.0
    pub pull: f32 = 6.0
    /// The fastest it goes, and backwards.
    pub top: f32 = 50.0
    pub top_back: f32 = 9.0
    /// How hard it brakes, in metres a second for each second.
    pub brakes: f32 = 10.0
    /// How well the tyres hold: 1 on a road, 0.3 on ice, 1.5 for racing.
    pub grip: f32 = 1.1
    /// How far the front wheels turn, in radians, and how much less of it at full speed.
    pub steers: f32 = 0.6
    pub calm: f32 = 0.75
    /// How far the springs give to each side, how often they swing in a second, and how quickly that calms down.
    pub travel: f32 = 0.16
    pub stiff: f32 = 1.7
    pub damp: f32 = 0.5
    pub gears: u32 = 5
    /// What the driver does, from `Hulls.drive`.
    pub gas: f32 = 0.0
    pub turn: f32 = 0.0
    pub brake: f32 = 0.0
    pub hand: bool = false
    /// From here on the engine writes: metres a second forwards, the gear (0 backwards), how quickly the engine turns from 0 to 1, how far the wheels are turned.
    pub pace: f32 = 0.0
    pub gear: u32 = 1
    pub turning: f32 = 0.0
    pub steer: f32 = 0.0
}
```

Four wheels: `across` and `along` from one to the other, and their axles so high above the middle of the body (below: less than 0).

```blood
pub fn HullCar.four(across: f32, along: f32, radius: f32, high: f32) -> HullCar
```

Makes a car of a body.

```blood
pub fn Hulls.car(mut w: Hulls, body: Entity, how: HullCar)
```

What the driver does. It goes on until something else is said.

```blood
pub fn Hulls.drive(mut w: Hulls, car: Entity, gas: f32, turn: f32, brake: f32 = 0.0, hand: bool = false)
```

Where to draw a wheel whose axle lies along x.

```blood
pub fn Hulls.wheel(w: Hulls, car: Entity, n: u64, rest: f32 = 1.0) -> Solid
```

In [`games/hull_car.blood`](../../games/hull_car.blood).
