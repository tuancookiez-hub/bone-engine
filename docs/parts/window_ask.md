# window_ask

What screens there are, and asking for a file with the system's own window. Both on Windows; elsewhere there is one screen, and no file.

    for s in games.screens() { say("${s.w} x ${s.h}, ${s.hertz} pictures a second") }
    g.window_on(1)                                                   // to the second screen
    if g.ask_file("Pictures", "*.png;*.jpg") is .Some(path) { ... }
    if g.ask_file("Levels", "*.level", save: true) is .Some(path) { ... }

While the player chooses, the game waits. Phones have no such window; there `g.share` hands things on.


```blood
pub struct ScreenFacts { pub x: i32 = 0, pub y: i32 = 0, pub w: u32 = 0, pub h: u32 = 0, pub hertz: u32 = 60, pub first: bool = true }
```

```blood
pub fn screens() -> Vec<ScreenFacts> needs { Os, std.Unsafe }
```

Puts the window into the middle of a screen, counted from 0.

```blood
pub fn Game.window_on(mut g: Game, n: u64) needs { Os, std.Unsafe }
```

```blood
pub struct AskHow { pub save: bool = false }
```

```blood
pub fn Game.ask_file(mut g: Game, words: str, kinds: str, how: AskHow = AskHow {}) -> Option<str> needs { Os, std.Unsafe }
```

In [`games/window_ask.blood`](../../games/window_ask.blood).
