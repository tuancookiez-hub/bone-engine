# speed

Shows how fast the game goes and what it is made of, in the left upper corner.

    if g.pressed(games.KEY_F1 + 2u32) { fast = !fast }
    g.mark("rules")                       // from here on it counts as this part, until the next mark
    ...
    g.mark("drawing")
    if fast { g.show_speed() }            // last, before `show`

The rows are milliseconds on the processor, the middle of the last second. "waiting" is handing over to the card and waiting for the screen. What the card itself needs is not told apart yet.


What follows belongs to this part.

```blood
pub fn Game.mark(mut g: Game, name: str) needs { Os }
```

Draws the panel. The first call begins the counting.

```blood
pub fn Game.show_speed(mut g: Game) needs { Machine }
```

In [`games/speed.blood`](../../games/speed.blood).
