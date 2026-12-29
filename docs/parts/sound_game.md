# sound_game

Sound in a game that begins with `Game.start`: effects, music, places and buses, on the thread of `games/sound_desk.blood`.

    let hit = g.sound("hit.wav")
    let song = g.sound("song.ogg")                                    // WAV, Ogg Vorbis, MP3; long packed ones are unpacked while they play
    g.music(song, 2.0)
    let _ = g.play(hit, volume: 0.5, side: -0.3, pitch: 1.1)
    let p = g.play_at(engine, car.place, again: true, near: 3.0)      // 3D, metres
    let _ = g.play_there(hit, x, y)                                   // on the page, or in the world of a 2D camera
    g.bus(games.EFFECTS, room: 0.3)

Nothing here waits: what is asked for is heard with the next picture.


Plays a sound: `g.play(hit)`, `g.play(hit, volume: 0.5, side: -0.3, pitch: 1.1)`. What comes back is for changing or stopping it.

```blood
pub fn Game.play(mut g: Game, sound: u32, how: Play = Play
```

One of several, each time a little different, so that steps and shots never sound the same twice: `g.play_any([step1, step2, step3], pitch: 1.0)`. `vary` is how much: 0.1 is up to a tenth higher or lower, and up to a fifth quieter.

```blood
pub fn Game.play_any(mut g: Game, sounds: [u32], how: Play = Play {}, vary: f32 = 0.08) -> Playing needs { Os }
```

Plays it at a place in 3D. `near`, `far` and `wall` go into the same call: `games/sound_space.blood`.

```blood
pub fn Game.play_at(mut g: Game, sound: u32, place: V3, how: Play = Play
```

Plays it at a place on the page, or in the world of the camera given to `listen_page`.

```blood
pub fn Game.play_there(mut g: Game, sound: u32, x: f32, y: f32, how: Play = Play
```

Who listens from now on: the camera in 3D, or in 2D. Once for each picture when it moves. Without it, `g.space.eye` or the middle of the page.

```blood
pub fn Game.listen(mut g: Game, eye: Eye)
```

```blood
pub fn Game.listen_page(mut g: Game, c: Camera)
```

How much the pitch changes while a sound comes nearer or goes away: 1 as in the world, 0 (the usual) not at all.

```blood
pub fn Game.doppler(mut g: Game, much: f32)
```

Changes a sound that plays: where it is, how much is between it and the listener (0 to 1), and the rest.

```blood
pub fn Game.move_sound(mut g: Game, p: Playing, place: V3)
```

```blood
pub fn Game.wall_sound(mut g: Game, p: Playing, wall: f32)
```

```blood
pub fn Game.tune_sound(mut g: Game, p: Playing, volume: f32, pitch: f32 = 1.0, side: f32 = 0.0)
```

Ends it within `fade` seconds.

```blood
pub fn Game.stop(mut g: Game, p: Playing, fade: f32 = 0.0)
```

Whether it can still be heard, or will be.

```blood
pub fn Game.sounding(g: Game, p: Playing) -> bool
```

Plays on and on. Another one later crosses over within `fade` seconds.

```blood
pub fn Game.music(mut g: Game, sound: u32, fade: f32 = 1.0, volume: f32 = 1.0)
```

```blood
pub fn Game.music_end(mut g: Game, fade: f32 = 1.0)
```

The volume and effects of a group: `g.bus(games.MUSIC, volume: 0.5, dull: 0.6)`. What is not named is off. `hold_sounds` lets a group stand still, and go on.

```blood
pub fn Game.bus(mut g: Game, group: u32, look: Bus = Bus
```

```blood
pub fn Game.hold_sounds(mut g: Game, group: u32, on: bool)
```

How loud everything is, from 0 to 1.

```blood
pub fn Game.volume(mut g: Game, to: f32)
```

What each voice does now, for showing it: `g.speaker()` is `.None` before the first sound.

```blood
pub fn Game.speaker(g: Game) -> Option<view Speaker>
```

In [`games/sound_game.blood`](../../games/sound_game.blood).
