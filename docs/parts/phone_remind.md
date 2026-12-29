# phone_remind

Reminders that come when the game is closed: "Your energy is full".

    g.remind("energy", "Energy is full", "Your island is waiting", 3600.0)          // in an hour
    g.remind_daily("gift", "Daily gift", "Come and open it", 18, 30)                // every day at half past six in the evening
    g.forget_reminder("energy")                                                     // the player is back, so nobody has to call him
    if g.reminded() is .Some(id) { if id == "gift" { open_gift() } }                // the game was opened by touching one, told once

The first one asks the player whether he wants them, so set it at a moment when that makes sense, and offer to switch them off. Afterwards
`if g.leaving { g.remind(...) }` is the best place. When he says no, nothing comes, and nothing else
changes. Setting one with an id that is there already replaces it.

Android needs `"reminders": true` in the game's app.json, or nothing comes. There they may come some minutes late while the phone sleeps. On a PC nothing happens.


```blood
pub fn Game.remind(mut g: Game, id: str, title: str, text: str, secs: f64) needs { Os, std.Unsafe }
```

```blood
pub fn Game.remind_daily(mut g: Game, id: str, title: str, text: str, hour: i32, minute: i32) needs { Os, std.Unsafe }
```

```blood
pub fn Game.forget_reminder(mut g: Game, id: str) needs { Os, std.Unsafe }
```

The id of the reminder that the player touched, once.

```blood
pub fn Game.reminded(mut g: Game) -> Option<str> needs { Os, std.Unsafe }
```

The player has answered, on any thread.

```blood
pub fn iphone_on_allowed(block: u64, yes: bool, error: u64)
```

Before the app has finished starting, or a touch that started it would be lost.

```blood
pub fn iphone_on_started(this: u64, word: u64, app: u64, options: u64) -> bool
```

```blood
pub fn iphone_on_tapped(this: u64, word: u64, center: u64, answer: u64, done: u64)
```

In [`games/phone_remind.blood`](../../games/phone_remind.blood).
