# replay

Recording what the player does, and playing it again: to find a fault that comes only sometimes, for a film, or for a ghost to race against.

    g.take_begin(seed)                                                // from the next picture on
    g.take_save("run.take")                                           // ends it and writes it to a file

    if g.take_play("run.take") is .Some(seed) { world = World.new(seed) }      // from now on keys, mouse, fingers, pads and time come from the file
    if !g.take_plays() { ... it is over, and the player has the game again ... }

The same comes out only when the game starts the same way and takes its chance from `Dice` with this seed, not from the clock.

And one picture at a time:

    g.halted = true                                                   // `g.step` is 0, everything that counts with it stands still
    g.step_once()                                                     // a sixtieth of a second goes by
    g.step_keys()                                                     // F8 halts and goes on, F9 does one step


```blood
pub fn Game.take_begin(mut g: Game, seed: u64 = 0)
```

The bytes of what was recorded, and the end of it.

```blood
pub fn Game.take_end(mut g: Game) -> Vec<u8>
```

```blood
pub fn Game.take_save(mut g: Game, path: str) -> bool needs { std.sys.Fs }
```

Gives back the seed.

```blood
pub fn Game.take_play_bytes(mut g: Game, move b: Vec<u8>) -> Option<u64>
```

```blood
pub fn Game.take_play(mut g: Game, path: str) -> Option<u64> needs { Os, std.sys.Fs, std.sys.Env, std.Unsafe }
```

```blood
pub fn Game.take_plays(g: Game) -> bool
```

```blood
pub fn Game.take_stop(mut g: Game)
```

```blood
pub fn Game.step_once(mut g: Game)
```

Before anything of the game itself, once for each picture.

```blood
pub fn Game.step_keys(mut g: Game)
```

In [`games/replay.blood`](../../games/replay.blood).
