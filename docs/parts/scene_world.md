# scene_world

The world of a scene: sky, sun, haze, colours and page. `level.world` may change at any time:

    level.world.hour = 18.0                          // the sun goes down
    level.world.clouds = 0.8
    level.world.look("night")                        // also morning, noon, dusk, studio

In a file it stands behind `world`, and only what differs from the plain light that files had before there was a sky.


One plain colour, a sky that follows the hour, or a picture all around.

```blood
pub enum SceneAir { Plain, Day, Picture }
```

```blood
pub struct SceneWorld {
    /// Whether the editor opens it in 2D.
    pub flat: bool = false
    /// The page that a 2D scene is made for.
    pub page_w: f32 = 1280.0
    pub page_h: f32 = 720.0
    pub back: u32 = 0xffb89f8c
    pub air: SceneAir = .Plain
    /// The sun stands as at `hour`, from 0 to 24, and stays `lean` degrees away from the top at noon. Otherwise `sun_high` and `sun_round` say where it is.
    pub by_hour: bool = false
    pub hour: f32 = 15.0
    pub lean: f32 = 35.0
    /// How high the sun stands and from where it shines, in degrees.
    pub sun_high: f32 = 52.0
    pub sun_round: f32 = 40.0
    pub sun_colour: u32 = 0xffdbf2ff
    pub sun_power: f32 = 3.0
    pub shadows: bool = true
    pub shadow_reach: f32 = 20.0
    // The sky: how bright, a colour over it, dust in the air, how much of it clouds cover, the wind, stars, and how bright nights are.
    pub air_power: f32 = 1.0
    pub air_tint: u32 = 0xffffffff
    pub dust: f32 = 1.0
    pub clouds: f32 = 0.45
    pub wind: f32 = 1.0
    pub stars: f32 = 1.0
    pub night: f32 = 1.0
    /// A picture twice as wide as high, and how many degrees it is turned.
    pub air_file: str = ""
    pub air_turn: f32 = 0.0
    /// Without a sky: the light from above and from below.
    pub sky: u32 = 0xff473329
    pub ground: u32 = 0xff0d0f12
    /// How thick the haze is. Above `haze_from` it gets thinner within `haze_high` metres; 0: the same everywhere.
    pub fog: f32 = 0.0
    pub haze_from: f32 = 0.0
    pub haze_high: f32 = 0.0
    // The last touch on the picture, as in `games/glow.blood`.
    pub glow: f32 = 0.10
    pub glow_from: f32 = 1.2
    pub brightness: f32 = 1.0
    pub contrast: f32 = 1.0
    pub vivid: f32 = 1.0
    pub warmth: f32 = 0.0
    pub rim: f32 = 0.0
    pub corners: f32 = 1.0
    pub corners_reach: f32 = 0.7
    /// What pulls things down: metres a second for each second, and dots in 2D.
    pub pull: f32 = 9.81
    pub pull2: f32 = 1200.0
    pub later: Vec<str> = []
}
```

How a new scene looks.

```blood
pub fn SceneWorld.new() -> SceneWorld
```

```blood
pub const SCENE_LOOKS: [str; 5]
```

Sun, sky, haze and colours all at once. The rest of the world stays. False for a word that is none of `SCENE_LOOKS`.

```blood
pub fn SceneWorld.look(mut w: SceneWorld, name: str) -> bool
```

The way to the sun.

```blood
pub fn SceneWorld.sun(w: SceneWorld) -> V3
```

In [`games/scene_world.blood`](../../games/scene_world.blood).
