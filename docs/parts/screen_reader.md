# screen_reader

Words for players who use a screen reader, such as NVDA or Narrator. Windows so far. They hear it in the voice and at the speed they are used to; without such a program nothing happens.

    let reader = games.ScreenReader.new()
    if menu.now_on() is .Some(words) { reader.say(g, words) }         // the chosen button, whenever another one is chosen

For players without one, `games/speak.blood` uses the system's own voice.


```blood
pub struct ScreenReader {}
```

```blood
pub fn ScreenReader.new() -> ScreenReader
```

```blood
pub fn ScreenReader.say(mut r: ScreenReader, g: Game, words: str) needs { Os, std.Unsafe }
```

In [`games/screen_reader.blood`](../../games/screen_reader.blood).
