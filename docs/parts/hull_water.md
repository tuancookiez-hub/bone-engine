# hull_water

Water that things float in, or sink, by what they weigh and how much room they take. It carries them along when it flows, and rocks them when it has waves.

    hulls.waters.push(games.HullWater { place: games.v3(0.0, 0.0, 20.0), size: games.v3(30.0, 4.0, 20.0) })           // the middle of its surface; how wide, deep and long
    let sea = games.HullWater { size: games.v3(400.0, 30.0, 400.0), wave: 0.3, wave_long: 9.0, ..games.HullWater.at(0.0) }

    hulls.waters[0].high(x, z, hulls.time)                       // how high it stands there now, to draw it and to float by hand
    if hulls.wet.get(e) is .Some(d) { if d.fresh { splash(d.hard) } }        // `d.share`: how much of it is under water, from 0 to 1

A thing floats when it weighs less than the water it takes the place of: a crate of one cubic metre below 1000 kilos. Characters that walk are not carried.


```blood
pub struct HullWater {
    pub place: V3 = V3 {}
    pub size: V3 = V3 { x: 100.0, y: 10.0, z: 100.0 }
    /// Kilos for each cubic metre.
    pub dense: f32 = 1000.0
    /// How strongly it brakes what moves in it.
    pub drag: f32 = 2.0
    /// Where it flows to, in metres a second.
    pub flow: V3 = V3 {}
    /// Half the height of its waves, the way from one to the next, and where they run, in radians.
    pub wave: f32 = 0.0
    pub wave_long: f32 = 8.0
    pub wave_way: f32 = 0.6
}
```

Water everywhere, with its surface at a height.

```blood
pub fn HullWater.at(high: f32) -> HullWater
```

How high the water stands at a place, at a time.

```blood
pub fn HullWater.high(w: HullWater, x: f32, z: f32, time: f32) -> f32
```

How a thing is in the water.

```blood
pub struct HullWet {
    /// How much of it is under water.
    pub share: f32
    /// It was not in the water in the step before, and how fast it came in.
    pub fresh: bool
    pub hard: f32
}
```

In [`games/hull_water.blood`](../../games/hull_water.blood).
