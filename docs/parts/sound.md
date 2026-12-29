# sound

Sounds and music, many at once. This only calculates: `Speaker` (sound_windows.blood) sends the result to the loudspeakers, and a test looks at the numbers.

    let hit = s.mixer.add(games.Sound.load("hit.wav")?)
    let song = s.mixer.add(games.Sound.load("song.wav")?)
    s.mixer.music(song, 2.0)
    let _ = s.mixer.play(hit, volume: 0.6, side: -0.3, pitch: 1.1)

Thousands of `play` in one picture are fine: the same sound starts again only after `gap` seconds, at most `most` of it are heard at once, and when all
voices are taken the quietest gives way.


Samples a second, everywhere in here.

```blood
pub const SOUND_RATE: u32
```

The groups that have a volume of their own. 2 to 7 are free for the game.

```blood
pub const EFFECTS: u32
```

```blood
pub const MUSIC: u32
```

A sound in memory. `dots` are its samples; with two sides first all of the left, then all of the right.

```blood
pub struct Sound {
    pub sides: u64
    pub dots: Vec<i16>
    /// Seconds before the same sound may start again. What comes earlier only makes the first one as loud as the loudest of them.
    pub gap: f32 = 0.03
    /// So many of it at once; one more ends the oldest.
    pub most: u32 = 8
}
```

From samples of one's own, lying as in `Sound.dots`: `sides` is 1 or 2.

```blood
pub fn Sound.of(move dots: Vec<i16>, sides: u64) -> Sound
```

How many samples each side has.

```blood
pub fn Sound.len(s: Sound) -> u64
```

```blood
pub fn Sound.seconds(s: Sound) -> f32
```

Whether it is unpacked only while it plays.

```blood
pub fn Sound.packed(s: Sound) -> bool
```

How a sound is played.

```blood
pub struct Play {
    pub volume: f32 = 1.0
    /// -1 is left, 0 the middle, 1 right.
    pub side: f32 = 0.0
    /// 2 is twice as fast and an octave higher.
    pub pitch: f32 = 1.0
    /// Over and over, until it is stopped.
    pub again: bool = false
    /// Seconds until it has its full volume.
    pub rise: f32 = 0.0
    pub group: u32 = EFFECTS
    /// Comes from there (`games/sound_space.blood`): as it is up to `near` metres, not heard beyond `far`, and `wall` tells how much is between, from 0 to 1.
    pub place: Option<V3> = .None
    pub near: f32 = 1.0
    pub far: f32 = 50.0
    pub wall: f32 = 0.0
}
```

A sound that was started, for changing or stopping it. Once it is over, this does nothing any more.

```blood
pub struct Playing {}
```

What `play` gives when nothing new was started.

```blood
pub const NOT_PLAYING: Playing
```

What one voice does now, for showing it. `loud` goes from 0 to about 1.

```blood
pub struct VoiceLook { pub sound: u32, pub group: u32, pub side: f32, pub loud: f32 }
```

```blood
pub struct Mixer {
    /// All sounds together.
    pub volume: f32 = 1.0
    /// What `mix` made: left and right in turn.
    pub out: Vec<i16> = []
    /// Who listens to sounds with a place.
    pub ear: Hearer = Hearer {}
}
```

64 voices are plenty for a game; more only make it louder.

```blood
pub fn Mixer.new(voices: u64 = 64) -> Mixer
```

Takes a sound in and gives the number to play it by.

```blood
pub fn Mixer.add(mut m: Mixer, move sound: Sound) -> u32
```

Gives the memory of a sound back, at once. Its number stays and plays nothing.

```blood
pub fn Mixer.forget(mut m: Mixer, sound: u32)
```

Starts a sound with the next piece that is mixed. Gives `NOT_PLAYING` when nothing new was started, because it had only just begun or all voices are louder.

```blood
pub fn Mixer.play(mut m: Mixer, sound: u32, how: Play = Play
```

Whether it can still be heard, or will be.

```blood
pub fn Mixer.playing(m: Mixer, p: Playing) -> bool
```

Ends a sound, within `fade` seconds.

```blood
pub fn Mixer.stop(mut m: Mixer, p: Playing, fade: f32 = 0.0)
```

```blood
pub fn Mixer.set_volume(mut m: Mixer, p: Playing, volume: f32)
```

```blood
pub fn Mixer.set_side(mut m: Mixer, p: Playing, side: f32)
```

```blood
pub fn Mixer.set_pitch(mut m: Mixer, p: Playing, pitch: f32)
```

The volume of a whole group, `EFFECTS`, `MUSIC` or one of the game's own.

```blood
pub fn Mixer.set_group(mut m: Mixer, group: u32, volume: f32)
```

The volume and the effects of a whole group (`games/sound_bus.blood`).

```blood
pub fn Mixer.bus(mut m: Mixer, group: u32, look: Bus = Bus
```

Puts a sound somewhere else, for one that was started with a place or not.

```blood
pub fn Mixer.set_place(mut m: Mixer, p: Playing, place: V3)
```

How much is between the sound and who listens: 0 nothing, 1 a thick wall.

```blood
pub fn Mixer.set_wall(mut m: Mixer, p: Playing, wall: f32)
```

Holds a group where it is, or lets it go on.

```blood
pub fn Mixer.pause(mut m: Mixer, group: u32, on: bool)
```

Ends a whole group.

```blood
pub fn Mixer.stop_group(mut m: Mixer, group: u32, fade: f32 = 0.0)
```

Plays music over and over. What played before goes within `fade` seconds while this one comes. The same music goes on as it is.

```blood
pub fn Mixer.music(mut m: Mixer, sound: u32, fade: f32 = 1.0, volume: f32 = 1.0, again: bool = true) -> Playing
```

```blood
pub fn Mixer.music_end(mut m: Mixer, fade: f32 = 1.0)
```

How many voices there are to look at, and what each does; `.None` while it is free.

```blood
pub fn Mixer.slots(m: Mixer) -> u64
```

```blood
pub fn Mixer.look(m: Mixer, slot: u64) -> Option<VoiceLook>
```

How many sounds are heard now.

```blood
pub fn Mixer.count(m: Mixer) -> u64
```

How much the limit at the top leaves, 1 when nothing is too loud.

```blood
pub fn Mixer.limited(m: Mixer) -> f32
```

In [`games/sound.blood`](../../games/sound.blood).
