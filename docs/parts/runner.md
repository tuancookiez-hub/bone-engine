# runner

A figure that runs and jumps in 2D, seen from the side: for platform games. It walks over tiles and through `games.Bodies`, up slopes and through floors that hold only from above.

    let hero = games.Runner.new(100.0, 100.0, 28.0, 44.0)
    let solid = games.RunnerTiles { solid: [1, 2, 3], from_above: [7] }        // numbers of tiles in the map
    while clock.due() {
        hero.steer(g.between("left", "right"), g.does("jump"))
        hero.step(clock.size, .Some(map), solid, .Some(bodies))
    }

A jump that is asked for a moment too early, or a moment after the edge, still counts, and a short press gives a small jump: that is what makes it feel right.


```blood
pub struct RunnerTiles { pub solid: Vec<u32> = [], pub from_above: Vec<u32> = [] }
```

```blood
pub struct Runner {
    /// Its middle, size and speed, in dots.
    pub x: f32
    pub y: f32
    pub w: f32
    pub h: f32
    pub dx: f32 = 0.0
    pub dy: f32 = 0.0
    /// The most it runs, and how many seconds until it does; `air` is how well it steers while it flies.
    pub speed: f32 = 280.0
    pub start: f32 = 0.08
    pub air: f32 = 0.6
    /// How high it jumps, in dots, and how long until it is up there.
    pub jump: f32 = 110.0
    pub rise: f32 = 0.36
    /// How many jumps it has in the air.
    pub more_jumps: u32 = 0
    /// Falls no faster than this.
    pub fall: f32 = 900.0
    /// Seconds that a jump still counts after the edge, and before the ground.
    pub late: f32 = 0.09
    pub early: f32 = 0.12
    /// Edges up to so many dots are walked over.
    pub climbs: f32 = 8.0
    /// What it stands on, and at which side there is a wall: -1, 0 or 1.
    pub stands: bool = false
    pub wall: i32 = 0
    /// True for the step in which it jumped, or landed.
    pub jumped: bool = false
    pub landed: bool = false
    /// Falls through floors that hold only from above.
    pub drops: bool = false
    pub meets: u32 = 0xffffffff
    pub skip: Entity = NOBODY
}
```

By its middle and size.

```blood
pub fn Runner.new(x: f32, y: f32, w: f32, h: f32) -> Runner
```

Where the player wants to go, from -1 to 1, and whether jump is held.

```blood
pub fn Runner.steer(mut r: Runner, way: f32, jump: bool)
```

```blood
pub fn Runner.step(mut r: Runner, step: f32, map: Option<view Tiles>, tiles: RunnerTiles, bodies: Option<view Bodies>)
```

In [`games/runner.blood`](../../games/runner.blood).
