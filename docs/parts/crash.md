# crash

What happened when the game stopped by itself, told at its next start; and a quicker start.

    if g.crash_watch("my-game") is .Some(report) { ... ask the player whether you may have it, or write it to a file ... }
    g.note("level 3 loaded")                                         // the last 60 of these stand in the report, with the time

    g.keep_programs("my-game")                                       // right after start: the card's programs are ready at once from the second start on

Nothing is ever sent anywhere by the engine. The files lie in the player's own folder for programs, under this name.


```blood
pub fn Game.crash_watch(mut g: Game, name: str) -> Option<str> needs { std.sys.Fs, std.sys.Env }
```

Written at once, so that it is there whatever happens next. Not for every picture.

```blood
pub fn Game.note(mut g: Game, words: str) needs { std.sys.Fs }
```

The card's programs from the last start. The card itself finds out whether they still fit.

```blood
pub fn Game.keep_programs(mut g: Game, name: str) needs { Card, std.Unsafe, std.sys.Fs, std.sys.Env }
```

In [`games/crash.blood`](../../games/crash.blood).
