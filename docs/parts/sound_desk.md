# sound_desk

The game's side of sound. The mixer works on a thread of its own, so music goes on while the window is dragged or a picture takes long.

    let s = games.Speaker.open()
    let hit = s.add(games.Sound.load("hit.wav")?)
    let song = s.add(games.Sound.load("song.ogg")?)
    let _ = s.music(song, 2.0)
    while g.next() { ... let _ = s.play(hit, volume: 0.6, side: -0.3, pitch: 1.1) ... s.feed(); g.show() }
    s.close()

Games that begin with `Game.start` have one already: `g.sound`, `g.play`, `g.music` and so on in `games/sound_game.blood`.

What the game asks for is written on a list, and `feed` hands the list to the thread once for each picture. Nothing in memory belongs to both sides but one
block behind a lock, which either side holds only while it copies.


`Zeros` uses the device but sends it only silence, for trials. `Nowhere` has no device and no thread: `mixer` does everything, for pictures of a game.

```blood
pub enum SoundTo { Loudspeakers, Zeros, Nowhere }
```

```blood
pub struct Speaker {
    /// Only for `.Nowhere`: otherwise the thread has its own, and this one stays empty.
    pub mixer: Mixer
    /// How often everything had been played before more came, which can be heard, and how often the device went away.
    pub gaps: u64 = 0
    pub lost: u64 = 0
    /// Buffers of 512 samples sent since the device was opened, and how many wait in line.
    pub sent: u64 = 0
    pub depth: u64 = 0
}
```

Whether there is a device now.

```blood
pub fn Speaker.connected(s: Speaker) -> bool
```

Takes a sound in and gives the number to play it by.

```blood
pub fn Speaker.add(mut s: Speaker, move sound: Sound) -> u32
```

Gives the memory of a sound back. Its number stays and plays nothing.

```blood
pub fn Speaker.forget(mut s: Speaker, sound: u32)
```

Starts a sound. Thousands in one picture are fine: see `Mixer`.

```blood
pub fn Speaker.play(mut s: Speaker, sound: u32, how: Play = Play
```

Plays music over and over. What played before goes within `fade` seconds while this one comes. The same music goes on as it is.

```blood
pub fn Speaker.music(mut s: Speaker, sound: u32, fade: f32 = 1.0, volume: f32 = 1.0, again: bool = true) -> Playing
```

```blood
pub fn Speaker.music_end(mut s: Speaker, fade: f32 = 1.0)
```

Ends a sound, or a whole group, within `fade` seconds.

```blood
pub fn Speaker.stop(mut s: Speaker, p: Playing, fade: f32 = 0.0)
```

```blood
pub fn Speaker.stop_group(mut s: Speaker, group: u32, fade: f32 = 0.0)
```

Changes a sound that plays.

```blood
pub fn Speaker.set_volume(mut s: Speaker, p: Playing, to: f32)
```

```blood
pub fn Speaker.set_side(mut s: Speaker, p: Playing, to: f32)
```

```blood
pub fn Speaker.set_pitch(mut s: Speaker, p: Playing, to: f32)
```

```blood
pub fn Speaker.set_wall(mut s: Speaker, p: Playing, to: f32)
```

```blood
pub fn Speaker.set_place(mut s: Speaker, p: Playing, to: V3)
```

Who listens to sounds with a place.

```blood
pub fn Speaker.listen(mut s: Speaker, to: Hearer)
```

The volume of a group, its effects, and whether it stands still.

```blood
pub fn Speaker.set_group(mut s: Speaker, group: u32, volume: f32)
```

```blood
pub fn Speaker.bus(mut s: Speaker, group: u32, bus: Bus = Bus
```

```blood
pub fn Speaker.pause(mut s: Speaker, group: u32, on: bool)
```

All sounds together.

```blood
pub fn Speaker.volume(mut s: Speaker, volume: f32)
```

Whether it can still be heard, or will be.

```blood
pub fn Speaker.playing(s: Speaker, p: Playing) -> bool
```

How many voices there are to look at, and what each does; `.None` while it is free.

```blood
pub fn Speaker.slots(s: Speaker) -> u64
```

```blood
pub fn Speaker.look(s: Speaker, slot: u64) -> Option<VoiceLook>
```

How much the limit at the top leaves, 1 when nothing is too loud.

```blood
pub fn Speaker.limited(s: Speaker) -> f32
```

In [`games/sound_desk.blood`](../../games/sound_desk.blood).
