# speak

The system's own voice reads something out: for players who cannot see well, and for trying out what people will say. Windows so far; elsewhere nothing is heard.

    let voice = games.Voice.new()
    voice.say("Three coins")                                         // at once; what it was saying ends
    voice.say("Press Enter to go on", wait: true)                    // after what it is saying
    voice.pace = 2                                                   // from -10, slow, to 10

For menus: `if menu.now_on() is .Some(words) { voice.say(words) }` reads the chosen button whenever another one is chosen.


```blood
pub struct Voice { pub pace: i32 = 0, pub volume: u32 = 100}
```

```blood
pub struct VoiceHow { pub wait: bool = false }
```

```blood
pub fn Voice.new() -> Voice
```

False when there is no voice.

```blood
pub fn Voice.say(mut v: Voice, words: str, how: VoiceHow = VoiceHow {}) -> bool needs { Os, std.Unsafe }
```

```blood
pub fn Voice.quiet(mut v: Voice) needs { Os, std.Unsafe }
```

The words of what is chosen in a menu, once each time another one is.

```blood
pub fn Menu.now_on(mut m: Menu) -> Option<str>
```

In [`games/speak.blood`](../../games/speak.blood).
