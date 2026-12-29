# sound_windows

The way to the loudspeakers, asked for straight from Windows (waveOut), and the thread that keeps it busy.

Small buffers of 512 samples wait in line, four of them (43 ms). The device wakes the thread after each one it has played. When the thread is held up, more
wait, up to eight (85 ms), and fewer again after five quiet seconds. Without a device, or when it disappears, the sounds go on unheard and it asks for one
again every two seconds.


Opens the way to the loudspeakers. Does not wait for the device, which may take half a second.

```blood
pub fn Speaker.open(to: SoundTo = .Loudspeakers, voices: u64 = 64) -> Speaker needs { Audio, std.Unsafe }
```

Once for each picture: hands over what the game asked for, and learns what plays. Hardly takes any time.

```blood
pub fn Speaker.feed(mut s: Speaker) needs { Audio, std.Unsafe }
```

Lets the sound fade within a few hundredths of a second, and ends the thread.

```blood
pub fn Speaker.close(mut s: Speaker) needs { Audio, std.Unsafe }
```

```blood
pub fn sound_thread(at: u64) -> u32
```

In [`games/sound_windows.blood`](../../games/sound_windows.blood).
