# phone_box

Phones: a game runs on a thread of its own, so that its loop can be the same as on the PC. The phone's own thread hears of fingers, of turning and of
going to the background, and puts them into a box. The game takes them out in `next`.

This file is the box and the game's side of it. The phone's side is `android_door.blood` and `iphone_door.blood`. A game may also live in a view of an
app; then both can send each other words:

    for word in g.heard() { if word == "again" { restart(mut w) } }      // from the app, in the order they came
    g.say("score 120")                                                   // to the app


What the phone's thread tells. `what` is one of the numbers below; `x` and `y` are dots of the screen.

```blood
pub struct PhoneNews { pub what: u32, pub id: u32 = 0, pub x: f32 = 0.0, pub y: f32 = 0.0 }
```

```blood
pub const PHONE_DOWN: u32
```

```blood
pub const PHONE_MOVE: u32
```

```blood
pub const PHONE_UP: u32
```

```blood
pub const PHONE_LOST: u32
```

`id` is a key as in `keys.blood` or a button as in `pads.blood`, `x` is 1 when it goes down.

```blood
pub const PHONE_KEY: u32
```

```blood
pub const PHONE_PAD: u32
```

`id` 0 is the left stick, 1 the right one, 2 both triggers.

```blood
pub const PHONE_STICK: u32
```

A letter in `id`, or 0 and a key in `x` that is only for typing, such as erasing.

```blood
pub const PHONE_TYPED: u32
```

Only from a browser: the wheel, and a mouse without a button.

```blood
pub const PHONE_WHEEL: u32
```

```blood
pub const PHONE_HOVER: u32
```

Taken as a whole by one thread at a time, never for longer than it takes to read or write it.

```blood
pub struct PhoneBox {
    /// What the card draws into: a window of Android, or a layer of the iPhone. 0 while there is none.
    pub window: u64 = 0
    /// The one that the game uses now. The phone may take a window away only when this is another one.
    pub holds: u64 = 0
    pub w: f32 = 0.0
    pub h: f32 = 0.0
    pub edges: [f32; 4] = [0.0, 0.0, 0.0, 0.0]
    /// Seen, and not covered by something else.
    pub front: bool = false
    pub quit: bool = false
    /// The game's thread is over.
    pub ended: bool = false
    /// The game is the whole app, and not a view in one.
    pub alone: bool = false
    pub news: Vec<PhoneNews> = []
    pub to_game: Vec<str> = []
    pub to_app: Vec<str> = []
    /// Android: where the files of the game are.
    pub files: u64 = 0
    /// Android: the page of the whole app, to close it when the game ends by itself.
    pub page: u64 = 0
    /// How the picture is turned: 0 upright, 1 to the left, 2 on its head, 3 to the right.
    pub turn: u32 = 0
    /// iPhone: the reminder that was touched.
    pub tapped: str = ""
    /// The function of C that runs the game.
    pub play: u64 = 0
    /// A game in a view of an app: whom to call when there are words for the app, and what with. `heard` is the memory of the last words given out.
    pub call: u64 = 0
    pub call_with: u64 = 0
    pub heard: u64 = 0
    /// The view of the iPhone.
    pub view: u64 = 0
}
```

```blood
pub fn phone_box_new(alone: bool) -> u64
```

Waits until the other thread has put it back.

```blood
pub fn phone_take(box: u64) -> PhoneBox needs { Os }
```

```blood
pub fn phone_put(box: u64, move b: PhoneBox)
```

```blood
pub fn phone_tell(box: u64, news: PhoneNews) needs { Os }
```

```blood
pub fn phone_front(box: u64, on: bool) needs { Os }
```

```blood
pub fn phone_size(box: u64, w: f32, h: f32) needs { Os }
```

```blood
pub fn phone_edges(box: u64, edges: [f32; 4]) needs { Os }
```

Gives the game something to draw into, or with 0 takes it away. Then it waits until the game has let go, two seconds at most.

```blood
pub fn phone_window(box: u64, window: u64) needs { Os }
```

Words for the game, and what it said.

```blood
pub fn phone_say(box: u64, words: str) needs { Os }
```

```blood
pub fn phone_said(box: u64) -> Vec<str> needs { Os }
```

Ends the game: its `next` gives false. True once its thread is over and the box is gone, false when it takes longer than two seconds.

```blood
pub fn phone_end(box: u64) -> bool needs { Os }
```

The last thing that a game's thread does.

```blood
pub fn phone_ended(box: u64) needs { Os }
```

The box of this game. The door writes its number into the program's settings before it starts the game's thread, so there is one game at a time.

```blood
pub const PHONE_BOX_NAME: std.ffi.CStr
```

```blood
pub fn phone_box() -> u64 needs { Os, std.Unsafe }
```

Words that the app around the game sent since they were last asked for. Always none on the PC.

```blood
pub fn Game.heard(mut g: Game) -> Vec<str>
```

Words for the app around the game. On the PC, and when the game is the whole app, nobody hears them.

```blood
pub fn Game.say(g: Game, words: str) needs { Os }
```

In [`games/phone_box.blood`](../../games/phone_box.blood).
