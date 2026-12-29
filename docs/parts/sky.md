# sky

The sky, worked out from where the sun stands: blue at noon, red in the evening, stars at night. Everything is lit by it from all around, and metals mirror it.

    g.space.sun = games.sun_at(17.5)                       // half past five in the afternoon
    g.space.air.clouds = 0.6
    g.space.air = games.Air { kind: .Picture, picture: .Some(sheet) }      // twice as wide as high, all around
    g.space.air.kind = .Plain                              // no sky: `g.back` behind everything

Once the sun is down the moon gives a little light, from the other side. `g.space.sun` always stays where you put it.


```blood
pub enum SkyKind { Day, Picture, Plain }
```

```blood
pub struct Air {
    pub kind: SkyKind = .Day
    /// How bright it is, and a tint over it.
    pub power: f32 = 1.0
    pub tint: V3 = V3 { x: 1.0, y: 1.0, z: 1.0 }
    /// Dust in the air: more makes it paler and widens the glow around the sun.
    pub dust: f32 = 1.0
    /// How much of the sky they cover, 0 to 1, and how fast the wind takes them.
    pub clouds: f32 = 0.45
    pub wind: f32 = 1.0
    pub stars: f32 = 1.0
    /// How bright nights are.
    pub night: f32 = 1.0
    /// For `.Picture`, and how far it is turned, in radians.
    pub picture: Option<Sheet> = .None
    pub turn: f32 = 0.0
    /// For a picture from `g.sky_hdr`: how bright its brightest dot is.
    pub range: f32 = 0.0
}
```

The way to the sun at an hour of the day, from 0 to 24. It rises in the east, where x grows, at six, and is highest in the south, where z grows. `lean` in radians is how far it stays away from the top at noon.

```blood
pub fn sun_at(hour: f32, lean: f32 = 0.6) -> V3
```

In [`games/sky.blood`](../../games/sky.blood).
