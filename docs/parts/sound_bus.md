# sound_bus

Buses: every group of sounds has a volume and effects of its own.

    g.bus(games.EFFECTS, room: 0.35, room_size: 0.8)                 // the footsteps in a cave
    g.bus(games.EFFECTS, echo: 0.4, echo_time: 0.3)                  // a valley
    g.bus(games.MUSIC, volume: 0.6, dull: 0.7)                       // the music while the game is paused
    g.bus(games.EFFECTS)                                             // all of it off again

What is not named is off. Changes come within a few hundredths of a second and do not click. `EFFECTS`, `MUSIC` and 2 to 7 are the groups.


```blood
pub struct Bus {
    pub volume: f32 = 1.0
    /// 0 is clear, 1 as from under water.
    pub dull: f32 = 0.0
    /// How loud what comes back is, after how many seconds, and how much of that comes back once more.
    pub echo: f32 = 0.0
    pub echo_time: f32 = 0.35
    pub echo_again: f32 = 0.4
    /// The sound of a room, from 0 to 1, and how large it is.
    pub room: f32 = 0.0
    pub room_size: f32 = 0.5
    /// How loud the low, middle and high tones are, 1 as they were: `games/sound_shape.blood`.
    pub low: f32 = 1.0
    pub middle: f32 = 1.0
    pub high: f32 = 1.0
    /// One voice as if it were several, from 0 to 1.
    pub chorus: f32 = 0.0
    /// Loud things stick out less and quiet ones are heard better, from 0 to 1.
    pub squeeze: f32 = 0.0
}
```

In [`games/sound_bus.blood`](../../games/sound_bus.blood).
