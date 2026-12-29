# sound_make

Simple effects, worked out instead of loaded.

    let shot = games.Sound.make(900.0, 0.18, to: 140.0, wave: .Square, volume: 0.4)
    let boom = games.Sound.make(90.0, 0.9, to: 35.0).over(games.Sound.make(0.0, 0.7, wave: .Noise, dark: 900.0), 0.0)


```blood
pub enum Tone { Sine, Triangle, Saw, Square, Noise }
```

```blood
pub struct Making {
    pub wave: Tone = .Sine
    /// The height it glides to, 0 for none.
    pub to: f32 = 0.0
    pub volume: f32 = 0.7
    /// Seconds: until it is loudest, from there to `level`, and until it is silent at its end.
    pub rise: f32 = 0.003
    pub fall: f32 = 0.08
    pub level: f32 = 0.5
    pub end: f32 = 0.08
    /// Takes away what is higher than this, 0 for nothing.
    pub dark: f32 = 0.0
    /// Another number gives another noise.
    pub seed: u32 = 1
}
```

A sound of `hz` waves a second, `seconds` long.

```blood
pub fn Sound.make(hz: f32, seconds: f32, how: Making = Making
```

Lays another sound over this one, from `at` seconds on.

```blood
pub fn Sound.over(a: Sound, other: Sound, at: f32, volume: f32 = 1.0) -> Sound
```

In [`games/sound_make.blood`](../../games/sound_make.blood).
