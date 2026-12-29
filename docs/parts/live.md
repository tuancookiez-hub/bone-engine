# live

Changing the rules while the game runs. Start it with the script instead of building it yourself:

    powershell -File tools/live.ps1 example_hello.main examples/hello

Whenever a file of the code is saved, the new version is built beside the running game. When it is ready it takes the place of the old one, with what that one hands over:

    let state = g.live_state() ?? games.Save.new()                   // at the start
    let score = state.get_whole("score") ?? 0
    while g.next() {
        if g.live_over() { let s = games.Save.new(); s.whole("score", score); g.live_hand(s); continue }
        ...
    }

A mistake in the code only shows its reason in the script's window, and the old version runs on. Without the script all three do nothing, so they can stay in the finished game.
Pictures, surfaces and shaders change by themselves already: `g.watch()` in `games/keep.blood`.


What the version before handed over. Once.

```blood
pub fn Game.live_state(mut g: Game) -> Option<Save> needs { std.sys.Fs, std.sys.Env }
```

Whether a new version waits. Looks four times a second.

```blood
pub fn Game.live_over(mut g: Game) -> bool needs { std.sys.Fs, std.sys.Env }
```

Hands over and ends: `next` gives false then.

```blood
pub fn Game.live_hand(mut g: Game, s: Save) needs { std.sys.Fs, std.sys.Env, std.sys.Stdio }
```

In [`games/live.blood`](../../games/live.blood).
