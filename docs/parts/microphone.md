# microphone

Listening, for games that are played by voice or that let players talk. Windows so far. Nothing is recorded before `start`, and nothing is kept or sent by the engine.

    let mic = games.Microphone.new()
    if !mic.start() { ... }                                          // none there, or not allowed. Ask the player first, in the game
    while g.next() {
        let new = mic.take()                                         // what came since the last picture: 48,000 numbers a second
        if mic.loud > 0.1 { jump() }
    }
    mic.stop()

`games.Sound.of(numbers, 1)` makes a sound of them to play.


```blood
pub struct Microphone { pub loud: f32 = 0.0}
```

```blood
pub fn Microphone.new() -> Microphone
```

```blood
pub fn Microphone.start(mut m: Microphone) -> bool needs { Os, std.Unsafe }
```

```blood
pub fn Microphone.take(mut m: Microphone) -> Vec<i16> needs { Os, std.Unsafe }
```

```blood
pub fn Microphone.stop(mut m: Microphone) needs { Os, std.Unsafe }
```

In [`games/microphone.blood`](../../games/microphone.blood).
