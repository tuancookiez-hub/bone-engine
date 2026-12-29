# sound_mix

The adding up of all voices, in pieces of 256 samples (5 ms). Every volume moves in a straight line from one piece to the next, so nothing clicks.


Makes the next `count` samples for both sides and leaves them in `out`.

```blood
pub fn Mixer.mix(mut m: Mixer, count: u64)
```

In [`games/sound_mix.blood`](../../games/sound_mix.blood).
