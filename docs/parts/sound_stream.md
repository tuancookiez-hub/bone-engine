# sound_stream

Packed songs (Ogg Vorbis and MP3) that are unpacked while they play, a few hundredths of a second ahead. A song of four minutes takes the 4 MB of its file instead of 46.

    let song = s.mixer.add(games.Sound.load("song.ogg")?)       // nothing else to do

Up to ten seconds long, `Sound.read` unpacks them at once, as effects should begin without any work. `Sound.unpacked` does it for any length.


WAV, Ogg Vorbis and MP3, and always unpacked as a whole: for long sounds that are played with another pitch many times at once.

```blood
pub fn Sound.unpacked(b: [u8]) -> Sound fails { BadSound }
```

In [`games/sound_stream.blood`](../../games/sound_stream.blood).
