# sound_wave

Sound files: WAV (8, 16, 24 and 32 bits or float), and Ogg Vorbis and MP3, which `sound_vorbis.blood` and `sound_mp3.blood` read. One or two sides, any rate from
1,000 to 384,000. What is broken is refused with the reason.

    let hit = games.Sound.load("hit.wav") catch { e => ... }


Why a file is no sound.

```blood
pub struct BadSound { pub why: str }
```

```blood
pub fn Sound.load(path: str) -> Sound needs { std.sys.Fs }
```

A whole file that is already in memory: WAV, Ogg Vorbis or MP3. Long packed ones stay packed and are unpacked while they play.

```blood
pub fn Sound.read(b: [u8]) -> Sound fails { BadSound }
```

The sound as a WAV file of 16 bits, for keeping it or looking at it. A packed one has to be unpacked first.

```blood
pub fn Sound.wav(s: Sound) -> Vec<u8>
```

In [`games/sound_wave.blood`](../../games/sound_wave.blood).
