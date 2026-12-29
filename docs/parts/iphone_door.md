# iphone_door

How a game begins on the iPhone, and what the iPhone's own thread tells it. `phone/iphone.sh` writes the few lines that call this; a game does not.

`iphone_begin` is for a game that is the whole app. A game inside an app gets a view from `iphone_view`, which that app places like any other: it
hears its own size, its free edges and its fingers.


The whole program. `play` is a function of C that runs the game and gets the number of its box.

```blood
pub fn iphone_begin(argc: i32, argv: u64, play: u64) -> i32 needs { Os, std.Unsafe }
```

Starts the thread that runs a game.

```blood
pub fn iphone_run(box: u64, play: u64) -> bool needs { Os, std.Unsafe }
```

The game's thread. When the game stops on a fault, the reason is written out.

```blood
pub fn iphone_on_body(box: u64) -> u64
```

A view that a game draws into, as an address of a UIView that belongs to the caller. On the phone's main thread.

```blood
pub fn iphone_view(box: u64) -> u64 needs { OsIphone }
```

Before the box of a view goes away: what the view hears from now on is for nobody.

```blood
pub fn iphone_view_ends(view: u64) needs { OsIphone }
```

```blood
pub fn iphone_on_scene(this: u64, word: u64, scene: u64, session: u64, options: u64)
```

```blood
pub fn iphone_on_front(this: u64, word: u64, scene: u64)
```

```blood
pub fn iphone_on_back(this: u64, word: u64, scene: u64)
```

The view has a size now, or another one.

```blood
pub fn iphone_on_layout(this: u64, word: u64)
```

```blood
pub fn iphone_on_layer(this: u64, word: u64) -> u64
```

```blood
pub fn iphone_on_yes(this: u64, word: u64) -> u64
```

All four of them.

```blood
pub fn iphone_on_edges(this: u64, word: u64) -> u64
```

```blood
pub fn iphone_on_down(this: u64, word: u64, touches: u64, event: u64)
```

```blood
pub fn iphone_on_move(this: u64, word: u64, touches: u64, event: u64)
```

```blood
pub fn iphone_on_up(this: u64, word: u64, touches: u64, event: u64)
```

```blood
pub fn iphone_on_lost(this: u64, word: u64, touches: u64, event: u64)
```

In [`games/iphone_door.blood`](../../games/iphone_door.blood).
