# keep

Gives back what a level brought, and shows files that change on the disk at once.

    let before = g.remember()                 // the menu, the hero: what stays
    load_level(mut g, 3)
    ...
    g.give_back(before)                       // every picture, surface and model that came since is gone, and its memory free

    g.watch(true)                             // while you make the game: save a picture, and the running game has it. Leave it out of the finished one

What was given back must not be drawn any more. Do it between two levels: it waits for the card.


How much there was at one moment.

```blood
pub struct Remembered {}
```

```blood
pub fn Game.remember(g: Game) -> Remembered
```

```blood
pub fn Game.give_back(mut g: Game, before: Remembered) needs { Card, std.Unsafe }
```

Looks for changed picture files from now on. One of another size than before is not taken.

```blood
pub fn Game.watch(mut g: Game, on: bool)
```

In [`games/keep.blood`](../../games/keep.blood).
